// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppKit
import CoreGraphics
import CoreTransferable
import Darwin
import Foundation
import PDFKit
import SpriteKit
import Swift
import SwiftUI
import UniformTypeIdentifiers
import simd

#if FUMA_MACOS && canImport(БиблиотекаSDK)
import БиблиотекаSDK
typealias ВладелецAPI<T: ~Copyable> = БиблиотекаSDK.ВладелецAPI<T>
private typealias СостояниеВладенияAPI = БиблиотекаSDK.СостояниеВладенияAPI
#else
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
#endif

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

    func прочитать<T>(_ тип: T.Type, _ имя: String) throws -> T {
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
            if T.self != DateInterval.self, let владелец = значение as? any СостояниеВладенияAPI {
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
                if Swift.type(of: вход as Any) != DateInterval.self, let владелец = вход as? any СостояниеВладенияAPI, владелец.передано,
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

let текстПамятиAPI = #"""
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
"""#

extension КаталогAPI {
    mutating func заполнить() {
        часть0()
        часть48()
        часть96()
        часть144()
        часть192()
        часть240()
        часть288()
        часть336()
        часть384()
        часть432()
        часть480()
        часть528()
        часть576()
        часть624()
        часть672()
        часть720()
        часть768()
        часть816()
        часть864()
        часть912()
        часть960()
        часть1008()
        часть1056()
        часть1104()
        часть1152()
        часть1200()
        часть1248()
        часть1296()
        часть1344()
        часть1392()
        часть1440()
        часть1488()
        часть1536()
        часть1584()
        часть1632()
        часть1680()
        часть1728()
        часть1776()
        часть1824()
        часть1872()
        часть1920()
        часть1968()
        часть2016()
        часть2064()
        часть2112()
        часть2160()
        часть2208()
        часть2256()
        часть2304()
        часть2352()
        часть2400()
        часть2448()
        часть2496()
        часть2544()
        часть2592()
        часть2640()
        часть2688()
        часть2736()
        часть2784()
        часть2832()
        часть2880()
        часть2928()
        часть2976()
        часть3024()
        часть3072()
    }

    private mutating func часть0() {
        добавить("AppKit.IndexPath.init(item:Int,section:Int)", "Foundation.IndexPath", "{ Foundation.IndexPath(item: $0, section: $1) } as @Sendable (Int, Int) -> Foundation.IndexPath", { Foundation.IndexPath(item: $0, section: $1) } as @Sendable (Int, Int) -> Foundation.IndexPath)
        добавить("AppKit.IndexPath.item(Foundation.IndexPath)", "Int", "{ $0.item } as @Sendable (Foundation.IndexPath) -> Int", { $0.item } as @Sendable (Foundation.IndexPath) -> Int)
        добавитьИзменение("AppKit.IndexPath.item(Foundation.IndexPath,Int) set", "Void", "{ $0.item = $1 } as @Sendable (inout Foundation.IndexPath, Int) -> Void", { $0.item = $1 } as @Sendable (inout Foundation.IndexPath, Int) -> Void)
        добавить("AppKit.IndexPath.section(Foundation.IndexPath)", "Int", "{ $0.section } as @Sendable (Foundation.IndexPath) -> Int", { $0.section } as @Sendable (Foundation.IndexPath) -> Int)
        добавитьИзменение("AppKit.IndexPath.section(Foundation.IndexPath,Int) set", "Void", "{ $0.section = $1 } as @Sendable (inout Foundation.IndexPath, Int) -> Void", { $0.section = $1 } as @Sendable (inout Foundation.IndexPath, Int) -> Void)
        добавить("AppKit.NSCollectionView.elementKindInterItemGapIndicator()", "String", "{ NSCollectionView.elementKindInterItemGapIndicator } as @MainActor @Sendable () -> String", { NSCollectionView.elementKindInterItemGapIndicator } as @MainActor @Sendable () -> String, главныйАктор: true)
        добавить("AppKit.NSCollectionView.elementKindSectionFooter()", "String", "{ NSCollectionView.elementKindSectionFooter } as @MainActor @Sendable () -> String", { NSCollectionView.elementKindSectionFooter } as @MainActor @Sendable () -> String, главныйАктор: true)
        добавить("AppKit.NSCollectionView.elementKindSectionHeader()", "String", "{ NSCollectionView.elementKindSectionHeader } as @MainActor @Sendable () -> String", { NSCollectionView.elementKindSectionHeader } as @MainActor @Sendable () -> String, главныйАктор: true)
        добавить("CoreGraphics.CGAffineTransform.concatenating(CGAffineTransform,CGAffineTransform)", "CGAffineTransform", "{ $0.concatenating($1) } as @Sendable (CGAffineTransform, CGAffineTransform) -> CGAffineTransform", { $0.concatenating($1) } as @Sendable (CGAffineTransform, CGAffineTransform) -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.identity()", "CGAffineTransform", "{ CGAffineTransform.identity } as @Sendable () -> CGAffineTransform", { CGAffineTransform.identity } as @Sendable () -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.init(CGFloat,CGFloat,CGFloat,CGFloat,CGFloat,CGFloat)", "CGAffineTransform", "{ CGAffineTransform($0, $1, $2, $3, $4, $5) } as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat) -> CGAffineTransform", { CGAffineTransform($0, $1, $2, $3, $4, $5) } as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat) -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.init(rotationAngle:CGFloat)", "CGAffineTransform", "{ CGAffineTransform(rotationAngle: $0) } as @Sendable (CGFloat) -> CGAffineTransform", { CGAffineTransform(rotationAngle: $0) } as @Sendable (CGFloat) -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.init(scaleX:CGFloat,y:CGFloat)", "CGAffineTransform", "{ CGAffineTransform(scaleX: $0, y: $1) } as @Sendable (CGFloat, CGFloat) -> CGAffineTransform", { CGAffineTransform(scaleX: $0, y: $1) } as @Sendable (CGFloat, CGFloat) -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.init(translationX:CGFloat,y:CGFloat)", "CGAffineTransform", "{ CGAffineTransform(translationX: $0, y: $1) } as @Sendable (CGFloat, CGFloat) -> CGAffineTransform", { CGAffineTransform(translationX: $0, y: $1) } as @Sendable (CGFloat, CGFloat) -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.inverted(CGAffineTransform)", "CGAffineTransform", "{ $0.inverted() } as @Sendable (CGAffineTransform) -> CGAffineTransform", { $0.inverted() } as @Sendable (CGAffineTransform) -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.isIdentity(CGAffineTransform)", "Bool", "{ $0.isIdentity } as @Sendable (CGAffineTransform) -> Bool", { $0.isIdentity } as @Sendable (CGAffineTransform) -> Bool)
        добавить("CoreGraphics.CGAffineTransform.rotated(CGAffineTransform,CGFloat)", "CGAffineTransform", "{ $0.rotated(by: $1) } as @Sendable (CGAffineTransform, CGFloat) -> CGAffineTransform", { $0.rotated(by: $1) } as @Sendable (CGAffineTransform, CGFloat) -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.scaledBy(CGAffineTransform,CGFloat,CGFloat)", "CGAffineTransform", "{ $0.scaledBy(x: $1, y: $2) } as @Sendable (CGAffineTransform, CGFloat, CGFloat) -> CGAffineTransform", { $0.scaledBy(x: $1, y: $2) } as @Sendable (CGAffineTransform, CGFloat, CGFloat) -> CGAffineTransform)
        добавить("CoreGraphics.CGAffineTransform.translatedBy(CGAffineTransform,CGFloat,CGFloat)", "CGAffineTransform", "{ $0.translatedBy(x: $1, y: $2) } as @Sendable (CGAffineTransform, CGFloat, CGFloat) -> CGAffineTransform", { $0.translatedBy(x: $1, y: $2) } as @Sendable (CGAffineTransform, CGFloat, CGFloat) -> CGAffineTransform)
        добавить("CoreGraphics.CGPoint.applying(CGPoint,CGAffineTransform)", "CGPoint", "{ $0.applying($1) } as @Sendable (CGPoint, CGAffineTransform) -> CGPoint", { $0.applying($1) } as @Sendable (CGPoint, CGAffineTransform) -> CGPoint)
        добавить("CoreGraphics.CGPoint.equalTo(CGPoint,CGPoint)", "Bool", "{ $0.equalTo($1) } as @Sendable (CGPoint, CGPoint) -> Bool", { $0.equalTo($1) } as @Sendable (CGPoint, CGPoint) -> Bool)
        добавить("CoreGraphics.CGPoint.init(x:Double,y:Double)", "CGPoint", "{ CGPoint(x: $0, y: $1) } as @Sendable (Double, Double) -> CGPoint", { CGPoint(x: $0, y: $1) } as @Sendable (Double, Double) -> CGPoint)
        добавить("CoreGraphics.CGPoint.init(x:Int,y:Int)", "CGPoint", "{ CGPoint(x: $0, y: $1) } as @Sendable (Int, Int) -> CGPoint", { CGPoint(x: $0, y: $1) } as @Sendable (Int, Int) -> CGPoint)
        добавить("CoreGraphics.CGPoint.zero()", "CGPoint", "{ CGPoint.zero } as @Sendable () -> CGPoint", { CGPoint.zero } as @Sendable () -> CGPoint)
        добавить("CoreGraphics.CGRect.applying(CGRect,CGAffineTransform)", "CGRect", "{ $0.applying($1) } as @Sendable (CGRect, CGAffineTransform) -> CGRect", { $0.applying($1) } as @Sendable (CGRect, CGAffineTransform) -> CGRect)
        добавить("CoreGraphics.CGRect.contains(CGRect,CGPoint)", "Bool", "{ $0.contains($1) } as @Sendable (CGRect, CGPoint) -> Bool", { $0.contains($1) } as @Sendable (CGRect, CGPoint) -> Bool)
        добавить("CoreGraphics.CGRect.contains(CGRect,CGRect)", "Bool", "{ $0.contains($1) } as @Sendable (CGRect, CGRect) -> Bool", { $0.contains($1) } as @Sendable (CGRect, CGRect) -> Bool)
        добавить("CoreGraphics.CGRect.equalTo(CGRect,CGRect)", "Bool", "{ $0.equalTo($1) } as @Sendable (CGRect, CGRect) -> Bool", { $0.equalTo($1) } as @Sendable (CGRect, CGRect) -> Bool)
        добавить("CoreGraphics.CGRect.height(CGRect)", "CGFloat", "{ $0.height } as @Sendable (CGRect) -> CGFloat", { $0.height } as @Sendable (CGRect) -> CGFloat)
        добавить("CoreGraphics.CGRect.init(x:CGFloat,y:CGFloat,width:CGFloat,height:CGFloat)", "CGRect", "{ CGRect(x: $0, y: $1, width: $2, height: $3) } as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat) -> CGRect", { CGRect(x: $0, y: $1, width: $2, height: $3) } as @Sendable (CGFloat, CGFloat, CGFloat, CGFloat) -> CGRect)
        добавить("CoreGraphics.CGRect.init(x:Double,y:Double,width:Double,height:Double)", "CGRect", "{ CGRect(x: $0, y: $1, width: $2, height: $3) } as @Sendable (Double, Double, Double, Double) -> CGRect", { CGRect(x: $0, y: $1, width: $2, height: $3) } as @Sendable (Double, Double, Double, Double) -> CGRect)
        добавить("CoreGraphics.CGRect.init(x:Int,y:Int,width:Int,height:Int)", "CGRect", "{ CGRect(x: $0, y: $1, width: $2, height: $3) } as @Sendable (Int, Int, Int, Int) -> CGRect", { CGRect(x: $0, y: $1, width: $2, height: $3) } as @Sendable (Int, Int, Int, Int) -> CGRect)
        добавить("CoreGraphics.CGRect.insetBy(CGRect,CGFloat,CGFloat)", "CGRect", "{ $0.insetBy(dx: $1, dy: $2) } as @Sendable (CGRect, CGFloat, CGFloat) -> CGRect", { $0.insetBy(dx: $1, dy: $2) } as @Sendable (CGRect, CGFloat, CGFloat) -> CGRect)
        добавить("CoreGraphics.CGRect.integral(CGRect)", "CGRect", "{ $0.integral } as @Sendable (CGRect) -> CGRect", { $0.integral } as @Sendable (CGRect) -> CGRect)
        добавить("CoreGraphics.CGRect.intersection(CGRect,CGRect)", "CGRect", "{ $0.intersection($1) } as @Sendable (CGRect, CGRect) -> CGRect", { $0.intersection($1) } as @Sendable (CGRect, CGRect) -> CGRect)
        добавить("CoreGraphics.CGRect.intersects(CGRect,CGRect)", "Bool", "{ $0.intersects($1) } as @Sendable (CGRect, CGRect) -> Bool", { $0.intersects($1) } as @Sendable (CGRect, CGRect) -> Bool)
        добавить("CoreGraphics.CGRect.isEmpty(CGRect)", "Bool", "{ $0.isEmpty } as @Sendable (CGRect) -> Bool", { $0.isEmpty } as @Sendable (CGRect) -> Bool)
        добавить("CoreGraphics.CGRect.isInfinite(CGRect)", "Bool", "{ $0.isInfinite } as @Sendable (CGRect) -> Bool", { $0.isInfinite } as @Sendable (CGRect) -> Bool)
        добавить("CoreGraphics.CGRect.isNull(CGRect)", "Bool", "{ $0.isNull } as @Sendable (CGRect) -> Bool", { $0.isNull } as @Sendable (CGRect) -> Bool)
        добавить("CoreGraphics.CGRect.maxX(CGRect)", "CGFloat", "{ $0.maxX } as @Sendable (CGRect) -> CGFloat", { $0.maxX } as @Sendable (CGRect) -> CGFloat)
        добавить("CoreGraphics.CGRect.maxY(CGRect)", "CGFloat", "{ $0.maxY } as @Sendable (CGRect) -> CGFloat", { $0.maxY } as @Sendable (CGRect) -> CGFloat)
        добавить("CoreGraphics.CGRect.midX(CGRect)", "CGFloat", "{ $0.midX } as @Sendable (CGRect) -> CGFloat", { $0.midX } as @Sendable (CGRect) -> CGFloat)
        добавить("CoreGraphics.CGRect.midY(CGRect)", "CGFloat", "{ $0.midY } as @Sendable (CGRect) -> CGFloat", { $0.midY } as @Sendable (CGRect) -> CGFloat)
        добавить("CoreGraphics.CGRect.minX(CGRect)", "CGFloat", "{ $0.minX } as @Sendable (CGRect) -> CGFloat", { $0.minX } as @Sendable (CGRect) -> CGFloat)
        добавить("CoreGraphics.CGRect.minY(CGRect)", "CGFloat", "{ $0.minY } as @Sendable (CGRect) -> CGFloat", { $0.minY } as @Sendable (CGRect) -> CGFloat)
        добавить("CoreGraphics.CGRect.offsetBy(CGRect,CGFloat,CGFloat)", "CGRect", "{ $0.offsetBy(dx: $1, dy: $2) } as @Sendable (CGRect, CGFloat, CGFloat) -> CGRect", { $0.offsetBy(dx: $1, dy: $2) } as @Sendable (CGRect, CGFloat, CGFloat) -> CGRect)
        добавить("CoreGraphics.CGRect.standardized(CGRect)", "CGRect", "{ $0.standardized } as @Sendable (CGRect) -> CGRect", { $0.standardized } as @Sendable (CGRect) -> CGRect)
        добавить("CoreGraphics.CGRect.union(CGRect,CGRect)", "CGRect", "{ $0.union($1) } as @Sendable (CGRect, CGRect) -> CGRect", { $0.union($1) } as @Sendable (CGRect, CGRect) -> CGRect)
    }

    private mutating func часть48() {
        добавить("CoreGraphics.CGRect.width(CGRect)", "CGFloat", "{ $0.width } as @Sendable (CGRect) -> CGFloat", { $0.width } as @Sendable (CGRect) -> CGFloat)
        добавить("CoreGraphics.CGRect.zero()", "CGRect", "{ CGRect.zero } as @Sendable () -> CGRect", { CGRect.zero } as @Sendable () -> CGRect)
        добавить("CoreGraphics.CGSize.applying(CGSize,CGAffineTransform)", "CGSize", "{ $0.applying($1) } as @Sendable (CGSize, CGAffineTransform) -> CGSize", { $0.applying($1) } as @Sendable (CGSize, CGAffineTransform) -> CGSize)
        добавить("CoreGraphics.CGSize.equalTo(CGSize,CGSize)", "Bool", "{ $0.equalTo($1) } as @Sendable (CGSize, CGSize) -> Bool", { $0.equalTo($1) } as @Sendable (CGSize, CGSize) -> Bool)
        добавить("CoreGraphics.CGSize.init(width:Double,height:Double)", "CGSize", "{ CGSize(width: $0, height: $1) } as @Sendable (Double, Double) -> CGSize", { CGSize(width: $0, height: $1) } as @Sendable (Double, Double) -> CGSize)
        добавить("CoreGraphics.CGSize.init(width:Int,height:Int)", "CGSize", "{ CGSize(width: $0, height: $1) } as @Sendable (Int, Int) -> CGSize", { CGSize(width: $0, height: $1) } as @Sendable (Int, Int) -> CGSize)
        добавить("CoreGraphics.CGSize.zero()", "CGSize", "{ CGSize.zero } as @Sendable () -> CGSize", { CGSize.zero } as @Sendable () -> CGSize)
        добавить("CoreGraphics.CGVector.init(dx:Double,dy:Double)", "CGVector", "{ CGVector(dx: $0, dy: $1) } as @Sendable (Double, Double) -> CGVector", { CGVector(dx: $0, dy: $1) } as @Sendable (Double, Double) -> CGVector)
        добавить("CoreGraphics.CGVector.init(dx:Int,dy:Int)", "CGVector", "{ CGVector(dx: $0, dy: $1) } as @Sendable (Int, Int) -> CGVector", { CGVector(dx: $0, dy: $1) } as @Sendable (Int, Int) -> CGVector)
        добавить("CoreGraphics.CGVector.zero()", "CGVector", "{ CGVector.zero } as @Sendable () -> CGVector", { CGVector.zero } as @Sendable () -> CGVector)
        добавить("CoreGraphics.acos(CGFloat)", "CGFloat", "CoreGraphics.acos as @Sendable (CGFloat) -> CGFloat", CoreGraphics.acos as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.acosh(CGFloat)", "CGFloat", "CoreGraphics.acosh as @Sendable (CGFloat) -> CGFloat", CoreGraphics.acosh as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.asin(CGFloat)", "CGFloat", "CoreGraphics.asin as @Sendable (CGFloat) -> CGFloat", CoreGraphics.asin as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.asinh(CGFloat)", "CGFloat", "CoreGraphics.asinh as @Sendable (CGFloat) -> CGFloat", CoreGraphics.asinh as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.atan(CGFloat)", "CGFloat", "CoreGraphics.atan as @Sendable (CGFloat) -> CGFloat", CoreGraphics.atan as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.atan2(CGFloat,CGFloat)", "CGFloat", "CoreGraphics.atan2 as @Sendable (CGFloat, CGFloat) -> CGFloat", CoreGraphics.atan2 as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("CoreGraphics.atanh(CGFloat)", "CGFloat", "CoreGraphics.atanh as @Sendable (CGFloat) -> CGFloat", CoreGraphics.atanh as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.cbrt(CGFloat)", "CGFloat", "CoreGraphics.cbrt as @Sendable (CGFloat) -> CGFloat", CoreGraphics.cbrt as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.copysign(CGFloat,CGFloat)", "CGFloat", "CoreGraphics.copysign as @Sendable (CGFloat, CGFloat) -> CGFloat", CoreGraphics.copysign as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("CoreGraphics.cos(CGFloat)", "CGFloat", "CoreGraphics.cos as @Sendable (CGFloat) -> CGFloat", CoreGraphics.cos as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.cosh(CGFloat)", "CGFloat", "CoreGraphics.cosh as @Sendable (CGFloat) -> CGFloat", CoreGraphics.cosh as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.erf(CGFloat)", "CGFloat", "CoreGraphics.erf as @Sendable (CGFloat) -> CGFloat", CoreGraphics.erf as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.erfc(CGFloat)", "CGFloat", "CoreGraphics.erfc as @Sendable (CGFloat) -> CGFloat", CoreGraphics.erfc as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.exp(CGFloat)", "CGFloat", "CoreGraphics.exp as @Sendable (CGFloat) -> CGFloat", CoreGraphics.exp as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.exp2(CGFloat)", "CGFloat", "CoreGraphics.exp2 as @Sendable (CGFloat) -> CGFloat", CoreGraphics.exp2 as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.expm1(CGFloat)", "CGFloat", "CoreGraphics.expm1 as @Sendable (CGFloat) -> CGFloat", CoreGraphics.expm1 as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.fdim(CGFloat,CGFloat)", "CGFloat", "CoreGraphics.fdim as @Sendable (CGFloat, CGFloat) -> CGFloat", CoreGraphics.fdim as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("CoreGraphics.fmax(CGFloat,CGFloat)", "CGFloat", "CoreGraphics.fmax as @Sendable (CGFloat, CGFloat) -> CGFloat", CoreGraphics.fmax as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("CoreGraphics.fmin(CGFloat,CGFloat)", "CGFloat", "CoreGraphics.fmin as @Sendable (CGFloat, CGFloat) -> CGFloat", CoreGraphics.fmin as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("CoreGraphics.hypot(CGFloat,CGFloat)", "CGFloat", "CoreGraphics.hypot as @Sendable (CGFloat, CGFloat) -> CGFloat", CoreGraphics.hypot as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("CoreGraphics.j0(CGFloat)", "CGFloat", "CoreGraphics.j0 as @Sendable (CGFloat) -> CGFloat", CoreGraphics.j0 as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.j1(CGFloat)", "CGFloat", "CoreGraphics.j1 as @Sendable (CGFloat) -> CGFloat", CoreGraphics.j1 as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.jn(Int,CGFloat)", "CGFloat", "CoreGraphics.jn as @Sendable (Int, CGFloat) -> CGFloat", CoreGraphics.jn as @Sendable (Int, CGFloat) -> CGFloat)
        добавить("CoreGraphics.kCGDisplayBlendNormal() get", "Double", "{ CoreGraphics.kCGDisplayBlendNormal } as @Sendable () -> Double", { CoreGraphics.kCGDisplayBlendNormal } as @Sendable () -> Double)
        добавить("CoreGraphics.kCGDisplayBlendSolidColor() get", "Double", "{ CoreGraphics.kCGDisplayBlendSolidColor } as @Sendable () -> Double", { CoreGraphics.kCGDisplayBlendSolidColor } as @Sendable () -> Double)
        добавить("CoreGraphics.log(CGFloat)", "CGFloat", "CoreGraphics.log as @Sendable (CGFloat) -> CGFloat", CoreGraphics.log as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.log10(CGFloat)", "CGFloat", "CoreGraphics.log10 as @Sendable (CGFloat) -> CGFloat", CoreGraphics.log10 as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.log1p(CGFloat)", "CGFloat", "CoreGraphics.log1p as @Sendable (CGFloat) -> CGFloat", CoreGraphics.log1p as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.log2(CGFloat)", "CGFloat", "CoreGraphics.log2 as @Sendable (CGFloat) -> CGFloat", CoreGraphics.log2 as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.logb(CGFloat)", "CGFloat", "CoreGraphics.logb as @Sendable (CGFloat) -> CGFloat", CoreGraphics.logb as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.nearbyint(CGFloat)", "CGFloat", "CoreGraphics.nearbyint as @Sendable (CGFloat) -> CGFloat", CoreGraphics.nearbyint as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.nextafter(CGFloat,CGFloat)", "CGFloat", "CoreGraphics.nextafter as @Sendable (CGFloat, CGFloat) -> CGFloat", CoreGraphics.nextafter as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("CoreGraphics.pow(CGFloat,CGFloat)", "CGFloat", "CoreGraphics.pow as @Sendable (CGFloat, CGFloat) -> CGFloat", CoreGraphics.pow as @Sendable (CGFloat, CGFloat) -> CGFloat)
        добавить("CoreGraphics.rint(CGFloat)", "CGFloat", "CoreGraphics.rint as @Sendable (CGFloat) -> CGFloat", CoreGraphics.rint as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.sin(CGFloat)", "CGFloat", "CoreGraphics.sin as @Sendable (CGFloat) -> CGFloat", CoreGraphics.sin as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.sinh(CGFloat)", "CGFloat", "CoreGraphics.sinh as @Sendable (CGFloat) -> CGFloat", CoreGraphics.sinh as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.tan(CGFloat)", "CGFloat", "CoreGraphics.tan as @Sendable (CGFloat) -> CGFloat", CoreGraphics.tan as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.tanh(CGFloat)", "CGFloat", "CoreGraphics.tanh as @Sendable (CGFloat) -> CGFloat", CoreGraphics.tanh as @Sendable (CGFloat) -> CGFloat)
    }

    private mutating func часть96() {
        добавить("CoreGraphics.tgamma(CGFloat)", "CGFloat", "CoreGraphics.tgamma as @Sendable (CGFloat) -> CGFloat", CoreGraphics.tgamma as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.y0(CGFloat)", "CGFloat", "CoreGraphics.y0 as @Sendable (CGFloat) -> CGFloat", CoreGraphics.y0 as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.y1(CGFloat)", "CGFloat", "CoreGraphics.y1 as @Sendable (CGFloat) -> CGFloat", CoreGraphics.y1 as @Sendable (CGFloat) -> CGFloat)
        добавить("CoreGraphics.yn(Int,CGFloat)", "CGFloat", "CoreGraphics.yn as @Sendable (Int, CGFloat) -> CGFloat", CoreGraphics.yn as @Sendable (Int, CGFloat) -> CGFloat)
        if #available(macOS 15.2, *) {
        добавитьОжидание("CoreTransferable.String.exported(String,UniformTypeIdentifiers.UTType?) async throws", "Foundation.Data", "{ try await $0.exported(as: $1) } as @Sendable (String, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data", { try await $0.exported(as: $1) } as @Sendable (String, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data, зависимости: ["UniformTypeIdentifiers"], начинаяСMacOS: "15.2")
        }
        if #available(macOS 15.2, *) {
        добавитьОжидание("CoreTransferable.String.init(importing:Foundation.Data,contentType:UniformTypeIdentifiers.UTType?) async throws", "String", "{ try await String(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> String", { try await String(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> String, зависимости: ["UniformTypeIdentifiers"], начинаяСMacOS: "15.2")
        }
        добавить("Darwin.getpagesize()", "Int32", "Darwin.getpagesize as @Sendable () -> Int32", Darwin.getpagesize as @Sendable () -> Int32)
        добавить("Darwin.getpid()", "Int32", "Darwin.getpid as @Sendable () -> Int32", Darwin.getpid as @Sendable () -> Int32)
        добавить("Darwin.mach_continuous_time()", "UInt64", "Darwin.mach_continuous_time as @Sendable () -> UInt64", Darwin.mach_continuous_time as @Sendable () -> UInt64)
        добавить("Foundation.Data.count(Data)", "Int", "{ $0.count } as @Sendable (Data) -> Int", { $0.count } as @Sendable (Data) -> Int)
        добавить("Foundation.Data.description(Data)", "String", "{ $0.description } as @Sendable (Data) -> String", { $0.description } as @Sendable (Data) -> String)
        добавить("Foundation.Data.init()", "Data", "{ Data() } as @Sendable () -> Data", { Data() } as @Sendable () -> Data)
        добавить("Foundation.Data.init(Data)", "Data", "{ Data($0) } as @Sendable (Data) -> Data", { Data($0) } as @Sendable (Data) -> Data)
        добавить("Foundation.Data.isEmpty(Data)", "Bool", "{ $0.isEmpty } as @Sendable (Data) -> Bool", { $0.isEmpty } as @Sendable (Data) -> Bool)
        добавить("Foundation.Data.underestimatedCount(Data)", "Int", "{ $0.underestimatedCount } as @Sendable (Data) -> Int", { $0.underestimatedCount } as @Sendable (Data) -> Int)
        добавить("Foundation.Date.addingTimeInterval(Date,TimeInterval)", "Date", "{ $0.addingTimeInterval($1) } as @Sendable (Date, TimeInterval) -> Date", { $0.addingTimeInterval($1) } as @Sendable (Date, TimeInterval) -> Date)
        добавить("Foundation.Date.advanced(Date,TimeInterval)", "Date", "{ $0.advanced(by: $1) } as @Sendable (Date, TimeInterval) -> Date", { $0.advanced(by: $1) } as @Sendable (Date, TimeInterval) -> Date)
        добавить("Foundation.Date.compare(Date,Date)", "ComparisonResult", "{ $0.compare($1) } as @Sendable (Date, Date) -> ComparisonResult", { $0.compare($1) } as @Sendable (Date, Date) -> ComparisonResult)
        добавить("Foundation.Date.distance(Date,Date)", "TimeInterval", "{ $0.distance(to: $1) } as @Sendable (Date, Date) -> TimeInterval", { $0.distance(to: $1) } as @Sendable (Date, Date) -> TimeInterval)
        добавить("Foundation.Date.distantFuture()", "Date", "{ Date.distantFuture } as @Sendable () -> Date", { Date.distantFuture } as @Sendable () -> Date)
        добавить("Foundation.Date.distantPast()", "Date", "{ Date.distantPast } as @Sendable () -> Date", { Date.distantPast } as @Sendable () -> Date)
        добавить("Foundation.Date.init(timeInterval:TimeInterval,since:Date)", "Date", "{ Date(timeInterval: $0, since: $1) } as @Sendable (TimeInterval, Date) -> Date", { Date(timeInterval: $0, since: $1) } as @Sendable (TimeInterval, Date) -> Date)
        добавить("Foundation.Date.init(timeIntervalSince1970:TimeInterval)", "Date", "{ Date(timeIntervalSince1970: $0) } as @Sendable (TimeInterval) -> Date", { Date(timeIntervalSince1970: $0) } as @Sendable (TimeInterval) -> Date)
        добавить("Foundation.Date.init(timeIntervalSinceReferenceDate:TimeInterval)", "Date", "{ Date(timeIntervalSinceReferenceDate: $0) } as @Sendable (TimeInterval) -> Date", { Date(timeIntervalSinceReferenceDate: $0) } as @Sendable (TimeInterval) -> Date)
        добавить("Foundation.Date.timeIntervalBetween1970AndReferenceDate()", "Double", "{ Date.timeIntervalBetween1970AndReferenceDate } as @Sendable () -> Double", { Date.timeIntervalBetween1970AndReferenceDate } as @Sendable () -> Double)
        добавить("Foundation.Date.timeIntervalSince(Date,Date)", "TimeInterval", "{ $0.timeIntervalSince($1) } as @Sendable (Date, Date) -> TimeInterval", { $0.timeIntervalSince($1) } as @Sendable (Date, Date) -> TimeInterval)
        добавить("Foundation.Date.timeIntervalSince1970(Date)", "TimeInterval", "{ $0.timeIntervalSince1970 } as @Sendable (Date) -> TimeInterval", { $0.timeIntervalSince1970 } as @Sendable (Date) -> TimeInterval)
        добавить("Foundation.Date.timeIntervalSinceReferenceDate(Date)", "TimeInterval", "{ $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval", { $0.timeIntervalSinceReferenceDate } as @Sendable (Date) -> TimeInterval)
        добавить("Foundation.Decimal.description(Decimal)", "String", "{ $0.description } as @Sendable (Decimal) -> String", { $0.description } as @Sendable (Decimal) -> String)
        добавить("Foundation.Decimal.init()", "Decimal", "{ Decimal() } as @Sendable () -> Decimal", { Decimal() } as @Sendable () -> Decimal)
        добавить("Foundation.Decimal.init(Int)", "Decimal", "{ Decimal($0) } as @Sendable (Int) -> Decimal", { Decimal($0) } as @Sendable (Int) -> Decimal)
        добавить("Foundation.Decimal.init(Int16)", "Decimal", "{ Decimal($0) } as @Sendable (Int16) -> Decimal", { Decimal($0) } as @Sendable (Int16) -> Decimal)
        добавить("Foundation.Decimal.init(Int32)", "Decimal", "{ Decimal($0) } as @Sendable (Int32) -> Decimal", { Decimal($0) } as @Sendable (Int32) -> Decimal)
        добавить("Foundation.Decimal.init(Int64)", "Decimal", "{ Decimal($0) } as @Sendable (Int64) -> Decimal", { Decimal($0) } as @Sendable (Int64) -> Decimal)
        добавить("Foundation.Decimal.init(Int8)", "Decimal", "{ Decimal($0) } as @Sendable (Int8) -> Decimal", { Decimal($0) } as @Sendable (Int8) -> Decimal)
        добавить("Foundation.Decimal.init(UInt)", "Decimal", "{ Decimal($0) } as @Sendable (UInt) -> Decimal", { Decimal($0) } as @Sendable (UInt) -> Decimal)
        добавить("Foundation.Decimal.init(UInt16)", "Decimal", "{ Decimal($0) } as @Sendable (UInt16) -> Decimal", { Decimal($0) } as @Sendable (UInt16) -> Decimal)
        добавить("Foundation.Decimal.init(UInt32)", "Decimal", "{ Decimal($0) } as @Sendable (UInt32) -> Decimal", { Decimal($0) } as @Sendable (UInt32) -> Decimal)
        добавить("Foundation.Decimal.init(UInt64)", "Decimal", "{ Decimal($0) } as @Sendable (UInt64) -> Decimal", { Decimal($0) } as @Sendable (UInt64) -> Decimal)
        добавить("Foundation.Decimal.init(UInt8)", "Decimal", "{ Decimal($0) } as @Sendable (UInt8) -> Decimal", { Decimal($0) } as @Sendable (UInt8) -> Decimal)
        добавить("Foundation.Decimal.isEqual(Decimal,Decimal)", "Bool", "{ $0.isEqual(to: $1) } as @Sendable (Decimal, Decimal) -> Bool", { $0.isEqual(to: $1) } as @Sendable (Decimal, Decimal) -> Bool)
        добавить("Foundation.Decimal.isFinite(Decimal)", "Bool", "{ $0.isFinite } as @Sendable (Decimal) -> Bool", { $0.isFinite } as @Sendable (Decimal) -> Bool)
        добавить("Foundation.Decimal.isLess(Decimal,Decimal)", "Bool", "{ $0.isLess(than: $1) } as @Sendable (Decimal, Decimal) -> Bool", { $0.isLess(than: $1) } as @Sendable (Decimal, Decimal) -> Bool)
        добавить("Foundation.Decimal.isZero(Decimal)", "Bool", "{ $0.isZero } as @Sendable (Decimal) -> Bool", { $0.isZero } as @Sendable (Decimal) -> Bool)
        добавить("Foundation.Decimal.magnitude(Decimal)", "Decimal", "{ $0.magnitude } as @Sendable (Decimal) -> Decimal", { $0.magnitude } as @Sendable (Decimal) -> Decimal)
        добавить("Foundation.Decimal.zero()", "Decimal", "{ Decimal.zero } as @Sendable () -> Decimal", { Decimal.zero } as @Sendable () -> Decimal)
        добавить("Foundation.InputStream.hasBytesAvailable(InputStream)", "Bool", "{ $0.hasBytesAvailable } as @MainActor @Sendable (InputStream) -> Bool", { $0.hasBytesAvailable } as @MainActor @Sendable (InputStream) -> Bool, главныйАктор: true)
        добавить("Foundation.InputStream.init(data:Data)", "InputStream", "{ InputStream(data: $0) } as @MainActor @Sendable (Data) -> InputStream", { InputStream(data: $0) } as @MainActor @Sendable (Data) -> InputStream, главныйАктор: true)
    }

    private mutating func часть144() {
        добавить("Foundation.NSHeight(NSRect)", "Double", "{ Foundation.NSHeight($0) } as @Sendable (NSRect) -> Double", { Foundation.NSHeight($0) } as @Sendable (NSRect) -> Double)
        добавить("Foundation.NSInsetRect(NSRect,Double,Double)", "NSRect", "{ Foundation.NSInsetRect($0, $1, $2) } as @Sendable (NSRect, Double, Double) -> NSRect", { Foundation.NSInsetRect($0, $1, $2) } as @Sendable (NSRect, Double, Double) -> NSRect)
        добавить("Foundation.NSMakePoint(Double,Double)", "NSPoint", "{ Foundation.NSMakePoint($0, $1) } as @Sendable (Double, Double) -> NSPoint", { Foundation.NSMakePoint($0, $1) } as @Sendable (Double, Double) -> NSPoint)
        добавить("Foundation.NSMakeRect(Double,Double,Double,Double)", "NSRect", "{ Foundation.NSMakeRect($0, $1, $2, $3) } as @Sendable (Double, Double, Double, Double) -> NSRect", { Foundation.NSMakeRect($0, $1, $2, $3) } as @Sendable (Double, Double, Double, Double) -> NSRect)
        добавить("Foundation.NSMakeSize(Double,Double)", "NSSize", "{ Foundation.NSMakeSize($0, $1) } as @Sendable (Double, Double) -> NSSize", { Foundation.NSMakeSize($0, $1) } as @Sendable (Double, Double) -> NSSize)
        добавить("Foundation.NSMaxX(NSRect)", "Double", "{ Foundation.NSMaxX($0) } as @Sendable (NSRect) -> Double", { Foundation.NSMaxX($0) } as @Sendable (NSRect) -> Double)
        добавить("Foundation.NSMaxY(NSRect)", "Double", "{ Foundation.NSMaxY($0) } as @Sendable (NSRect) -> Double", { Foundation.NSMaxY($0) } as @Sendable (NSRect) -> Double)
        добавить("Foundation.NSMidX(NSRect)", "Double", "{ Foundation.NSMidX($0) } as @Sendable (NSRect) -> Double", { Foundation.NSMidX($0) } as @Sendable (NSRect) -> Double)
        добавить("Foundation.NSMidY(NSRect)", "Double", "{ Foundation.NSMidY($0) } as @Sendable (NSRect) -> Double", { Foundation.NSMidY($0) } as @Sendable (NSRect) -> Double)
        добавить("Foundation.NSMinX(NSRect)", "Double", "{ Foundation.NSMinX($0) } as @Sendable (NSRect) -> Double", { Foundation.NSMinX($0) } as @Sendable (NSRect) -> Double)
        добавить("Foundation.NSMinY(NSRect)", "Double", "{ Foundation.NSMinY($0) } as @Sendable (NSRect) -> Double", { Foundation.NSMinY($0) } as @Sendable (NSRect) -> Double)
        добавить("Foundation.NSNotFound() get", "Int", "{ Foundation.NSNotFound } as @Sendable () -> Int", { Foundation.NSNotFound } as @Sendable () -> Int)
        добавить("Foundation.NSOffsetRect(NSRect,Double,Double)", "NSRect", "{ Foundation.NSOffsetRect($0, $1, $2) } as @Sendable (NSRect, Double, Double) -> NSRect", { Foundation.NSOffsetRect($0, $1, $2) } as @Sendable (NSRect, Double, Double) -> NSRect)
        добавить("Foundation.NSOrthography.init(dominantScript:String,languageMap:[String : [String]])", "NSOrthography", "{ NSOrthography(dominantScript: $0, languageMap: $1) } as @MainActor @Sendable (String, [String : [String]]) -> NSOrthography", { NSOrthography(dominantScript: $0, languageMap: $1) } as @MainActor @Sendable (String, [String : [String]]) -> NSOrthography, главныйАктор: true)
        добавить("Foundation.NSOrthography.languages(NSOrthography,String)", "[String]?", "{ $0.languages(forScript: $1) } as @MainActor @Sendable (NSOrthography, String) -> [String]?", { $0.languages(forScript: $1) } as @MainActor @Sendable (NSOrthography, String) -> [String]?, главныйАктор: true)
        добавить("Foundation.NSRegularExpression.Options.init()", "NSRegularExpression.Options", "{ NSRegularExpression.Options() } as @Sendable () -> NSRegularExpression.Options", { NSRegularExpression.Options() } as @Sendable () -> NSRegularExpression.Options)
        добавить("Foundation.NSRegularExpression.init(pattern:String,options:NSRegularExpression.Options) throws", "NSRegularExpression", "{ try NSRegularExpression(pattern: $0, options: $1) } as @Sendable (String, NSRegularExpression.Options) throws -> NSRegularExpression", { try NSRegularExpression(pattern: $0, options: $1) } as @Sendable (String, NSRegularExpression.Options) throws -> NSRegularExpression)
        добавить("Foundation.NSRegularExpression.numberOfCaptureGroups(NSRegularExpression)", "Int", "{ $0.numberOfCaptureGroups } as @Sendable (NSRegularExpression) -> Int", { $0.numberOfCaptureGroups } as @Sendable (NSRegularExpression) -> Int)
        добавить("Foundation.NSRegularExpression.pattern(NSRegularExpression)", "String", "{ $0.pattern } as @Sendable (NSRegularExpression) -> String", { $0.pattern } as @Sendable (NSRegularExpression) -> String)
        добавить("Foundation.NSString.path(withComponents:[String])", "String", "{ NSString.path(withComponents: $0) } as @Sendable ([String]) -> String", { NSString.path(withComponents: $0) } as @Sendable ([String]) -> String)
        добавить("Foundation.NSWidth(NSRect)", "Double", "{ Foundation.NSWidth($0) } as @Sendable (NSRect) -> Double", { Foundation.NSWidth($0) } as @Sendable (NSRect) -> Double)
        добавить("Foundation.Progress.cancel(Progress)", "Void", "{ $0.cancel() } as @Sendable (Progress) -> Void", { $0.cancel() } as @Sendable (Progress) -> Void)
        добавить("Foundation.Progress.completedUnitCount(Progress)", "Int64", "{ $0.completedUnitCount } as @Sendable (Progress) -> Int64", { $0.completedUnitCount } as @Sendable (Progress) -> Int64)
        добавитьИзменение("Foundation.Progress.completedUnitCount(Progress,Int64) set", "Void", "{ $0.completedUnitCount = $1 } as @Sendable (inout Progress, Int64) -> Void", { $0.completedUnitCount = $1 } as @Sendable (inout Progress, Int64) -> Void)
        добавить("Foundation.Progress.init(totalUnitCount:Int64)", "Progress", "{ Progress(totalUnitCount: $0) } as @Sendable (Int64) -> Progress", { Progress(totalUnitCount: $0) } as @Sendable (Int64) -> Progress)
        добавить("Foundation.Progress.isCancelled(Progress)", "Bool", "{ $0.isCancelled } as @Sendable (Progress) -> Bool", { $0.isCancelled } as @Sendable (Progress) -> Bool)
        добавить("Foundation.Progress.isPaused(Progress)", "Bool", "{ $0.isPaused } as @Sendable (Progress) -> Bool", { $0.isPaused } as @Sendable (Progress) -> Bool)
        добавить("Foundation.Progress.pause(Progress)", "Void", "{ $0.pause() } as @Sendable (Progress) -> Void", { $0.pause() } as @Sendable (Progress) -> Void)
        добавить("Foundation.Progress.resume(Progress)", "Void", "{ $0.resume() } as @Sendable (Progress) -> Void", { $0.resume() } as @Sendable (Progress) -> Void)
        добавить("Foundation.URL.absoluteString(URL)", "String", "{ $0.absoluteString } as @Sendable (URL) -> String", { $0.absoluteString } as @Sendable (URL) -> String)
        добавить("Foundation.URL.absoluteURL(URL)", "URL", "{ $0.absoluteURL } as @Sendable (URL) -> URL", { $0.absoluteURL } as @Sendable (URL) -> URL)
        добавить("Foundation.URL.appending(URL,[URLQueryItem])", "URL", "{ $0.appending(queryItems: $1) } as @Sendable (URL, [URLQueryItem]) -> URL", { $0.appending(queryItems: $1) } as @Sendable (URL, [URLQueryItem]) -> URL)
        добавить("Foundation.URL.appendingPathExtension(URL,String)", "URL", "{ $0.appendingPathExtension($1) } as @Sendable (URL, String) -> URL", { $0.appendingPathExtension($1) } as @Sendable (URL, String) -> URL)
        добавить("Foundation.URL.baseURL(URL)", "URL?", "{ $0.baseURL } as @Sendable (URL) -> URL?", { $0.baseURL } as @Sendable (URL) -> URL?)
        добавить("Foundation.URL.dataRepresentation(URL)", "Data", "{ $0.dataRepresentation } as @Sendable (URL) -> Data", { $0.dataRepresentation } as @Sendable (URL) -> Data)
        добавить("Foundation.URL.deletingLastPathComponent(URL)", "URL", "{ $0.deletingLastPathComponent() } as @Sendable (URL) -> URL", { $0.deletingLastPathComponent() } as @Sendable (URL) -> URL)
        добавить("Foundation.URL.deletingPathExtension(URL)", "URL", "{ $0.deletingPathExtension() } as @Sendable (URL) -> URL", { $0.deletingPathExtension() } as @Sendable (URL) -> URL)
        добавить("Foundation.URL.fragment(URL,Bool)", "String?", "{ $0.fragment(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", { $0.fragment(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
        добавить("Foundation.URL.hasDirectoryPath(URL)", "Bool", "{ $0.hasDirectoryPath } as @Sendable (URL) -> Bool", { $0.hasDirectoryPath } as @Sendable (URL) -> Bool)
        добавить("Foundation.URL.host(URL,Bool)", "String?", "{ $0.host(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", { $0.host(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
        добавить("Foundation.URL.init(dataRepresentation:Data,relativeTo:URL?,isAbsolute:Bool)", "URL?", "{ URL(dataRepresentation: $0, relativeTo: $1, isAbsolute: $2) } as @Sendable (Data, URL?, Bool) -> URL?", { URL(dataRepresentation: $0, relativeTo: $1, isAbsolute: $2) } as @Sendable (Data, URL?, Bool) -> URL?)
        добавить("Foundation.URL.init(string:String)", "URL?", "{ URL(string: $0) } as @Sendable (String) -> URL?", { URL(string: $0) } as @Sendable (String) -> URL?)
        добавить("Foundation.URL.init(string:String,encodingInvalidCharacters:Bool)", "URL?", "{ URL(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URL?", { URL(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URL?)
        добавить("Foundation.URL.init(string:String,relativeTo:URL?)", "URL?", "{ URL(string: $0, relativeTo: $1) } as @Sendable (String, URL?) -> URL?", { URL(string: $0, relativeTo: $1) } as @Sendable (String, URL?) -> URL?)
        добавить("Foundation.URL.isFileURL(URL)", "Bool", "{ $0.isFileURL } as @Sendable (URL) -> Bool", { $0.isFileURL } as @Sendable (URL) -> Bool)
        добавить("Foundation.URL.lastPathComponent(URL)", "String", "{ $0.lastPathComponent } as @Sendable (URL) -> String", { $0.lastPathComponent } as @Sendable (URL) -> String)
        добавить("Foundation.URL.path(URL,Bool)", "String", "{ $0.path(percentEncoded: $1) } as @Sendable (URL, Bool) -> String", { $0.path(percentEncoded: $1) } as @Sendable (URL, Bool) -> String)
        добавить("Foundation.URL.pathExtension(URL)", "String", "{ $0.pathExtension } as @Sendable (URL) -> String", { $0.pathExtension } as @Sendable (URL) -> String)
    }

    private mutating func часть192() {
        добавить("Foundation.URL.port(URL)", "Int?", "{ $0.port } as @Sendable (URL) -> Int?", { $0.port } as @Sendable (URL) -> Int?)
        добавить("Foundation.URL.query(URL,Bool)", "String?", "{ $0.query(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", { $0.query(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
        добавить("Foundation.URL.relativePath(URL)", "String", "{ $0.relativePath } as @Sendable (URL) -> String", { $0.relativePath } as @Sendable (URL) -> String)
        добавить("Foundation.URL.relativeString(URL)", "String", "{ $0.relativeString } as @Sendable (URL) -> String", { $0.relativeString } as @Sendable (URL) -> String)
        добавить("Foundation.URL.scheme(URL)", "String?", "{ $0.scheme } as @Sendable (URL) -> String?", { $0.scheme } as @Sendable (URL) -> String?)
        добавить("Foundation.URL.standardized(URL)", "URL", "{ $0.standardized } as @Sendable (URL) -> URL", { $0.standardized } as @Sendable (URL) -> URL)
        добавить("Foundation.URLQueryItem.init(name:String,value:String?)", "URLQueryItem", "{ URLQueryItem(name: $0, value: $1) } as @Sendable (String, String?) -> URLQueryItem", { URLQueryItem(name: $0, value: $1) } as @Sendable (String, String?) -> URLQueryItem)
        добавить("Foundation.UUID.debugDescription(UUID)", "String", "{ $0.debugDescription } as @Sendable (UUID) -> String", { $0.debugDescription } as @Sendable (UUID) -> String)
        добавить("Foundation.UUID.description(UUID)", "String", "{ $0.description } as @Sendable (UUID) -> String", { $0.description } as @Sendable (UUID) -> String)
        добавить("Foundation.UUID.init(uuidString:String)", "UUID?", "{ UUID(uuidString: $0) } as @Sendable (String) -> UUID?", { UUID(uuidString: $0) } as @Sendable (String) -> UUID?)
        добавить("Foundation.UUID.uuidString(UUID)", "String", "{ $0.uuidString } as @Sendable (UUID) -> String", { $0.uuidString } as @Sendable (UUID) -> String)
        добавить("PDFKit.PDFActionURL.init(url:Foundation.URL)", "PDFActionURL", "{ PDFActionURL(url: $0) } as @MainActor @Sendable (Foundation.URL) -> PDFActionURL", { PDFActionURL(url: $0) } as @MainActor @Sendable (Foundation.URL) -> PDFActionURL, главныйАктор: true)
        добавить("PDFKit.PDFActionURL.url(PDFActionURL)", "Foundation.URL?", "{ $0.url } as @MainActor @Sendable (PDFActionURL) -> Foundation.URL?", { $0.url } as @MainActor @Sendable (PDFActionURL) -> Foundation.URL?, главныйАктор: true)
        добавить("SpriteKit.SpriteView.DebugOptions.contains(SpriteView.DebugOptions,SpriteView.DebugOptions)", "Bool", "{ $0.contains($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool", { $0.contains($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.init()", "SpriteView.DebugOptions", "{ SpriteView.DebugOptions() } as @Sendable () -> SpriteView.DebugOptions", { SpriteView.DebugOptions() } as @Sendable () -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.init(rawValue:Int)", "SpriteView.DebugOptions", "{ SpriteView.DebugOptions(rawValue: $0) } as @Sendable (Int) -> SpriteView.DebugOptions", { SpriteView.DebugOptions(rawValue: $0) } as @Sendable (Int) -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.intersection(SpriteView.DebugOptions,SpriteView.DebugOptions)", "SpriteView.DebugOptions", "{ $0.intersection($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> SpriteView.DebugOptions", { $0.intersection($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.isDisjoint(SpriteView.DebugOptions,SpriteView.DebugOptions)", "Bool", "{ $0.isDisjoint(with: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool", { $0.isDisjoint(with: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.isEmpty(SpriteView.DebugOptions)", "Bool", "{ $0.isEmpty } as @Sendable (SpriteView.DebugOptions) -> Bool", { $0.isEmpty } as @Sendable (SpriteView.DebugOptions) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.isStrictSubset(SpriteView.DebugOptions,SpriteView.DebugOptions)", "Bool", "{ $0.isStrictSubset(of: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool", { $0.isStrictSubset(of: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.isStrictSuperset(SpriteView.DebugOptions,SpriteView.DebugOptions)", "Bool", "{ $0.isStrictSuperset(of: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool", { $0.isStrictSuperset(of: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.isSubset(SpriteView.DebugOptions,SpriteView.DebugOptions)", "Bool", "{ $0.isSubset(of: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool", { $0.isSubset(of: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.isSuperset(SpriteView.DebugOptions,SpriteView.DebugOptions)", "Bool", "{ $0.isSuperset(of: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool", { $0.isSuperset(of: $1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.rawValue(SpriteView.DebugOptions)", "Int", "{ $0.rawValue } as @Sendable (SpriteView.DebugOptions) -> Int", { $0.rawValue } as @Sendable (SpriteView.DebugOptions) -> Int, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.showsDrawCount()", "SpriteView.DebugOptions", "{ SpriteView.DebugOptions.showsDrawCount } as @Sendable () -> SpriteView.DebugOptions", { SpriteView.DebugOptions.showsDrawCount } as @Sendable () -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.showsFPS()", "SpriteView.DebugOptions", "{ SpriteView.DebugOptions.showsFPS } as @Sendable () -> SpriteView.DebugOptions", { SpriteView.DebugOptions.showsFPS } as @Sendable () -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.showsFields()", "SpriteView.DebugOptions", "{ SpriteView.DebugOptions.showsFields } as @Sendable () -> SpriteView.DebugOptions", { SpriteView.DebugOptions.showsFields } as @Sendable () -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.showsNodeCount()", "SpriteView.DebugOptions", "{ SpriteView.DebugOptions.showsNodeCount } as @Sendable () -> SpriteView.DebugOptions", { SpriteView.DebugOptions.showsNodeCount } as @Sendable () -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.showsPhysics()", "SpriteView.DebugOptions", "{ SpriteView.DebugOptions.showsPhysics } as @Sendable () -> SpriteView.DebugOptions", { SpriteView.DebugOptions.showsPhysics } as @Sendable () -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.showsQuadCount()", "SpriteView.DebugOptions", "{ SpriteView.DebugOptions.showsQuadCount } as @Sendable () -> SpriteView.DebugOptions", { SpriteView.DebugOptions.showsQuadCount } as @Sendable () -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.subtracting(SpriteView.DebugOptions,SpriteView.DebugOptions)", "SpriteView.DebugOptions", "{ $0.subtracting($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> SpriteView.DebugOptions", { $0.subtracting($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.symmetricDifference(SpriteView.DebugOptions,SpriteView.DebugOptions)", "SpriteView.DebugOptions", "{ $0.symmetricDifference($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> SpriteView.DebugOptions", { $0.symmetricDifference($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.DebugOptions.union(SpriteView.DebugOptions,SpriteView.DebugOptions)", "SpriteView.DebugOptions", "{ $0.union($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> SpriteView.DebugOptions", { $0.union($1) } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> SpriteView.DebugOptions, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.allowsTransparency()", "SpriteView.Options", "{ SpriteView.Options.allowsTransparency } as @Sendable () -> SpriteView.Options", { SpriteView.Options.allowsTransparency } as @Sendable () -> SpriteView.Options, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.contains(SpriteView.Options,SpriteView.Options)", "Bool", "{ $0.contains($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool", { $0.contains($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.ignoresSiblingOrder()", "SpriteView.Options", "{ SpriteView.Options.ignoresSiblingOrder } as @Sendable () -> SpriteView.Options", { SpriteView.Options.ignoresSiblingOrder } as @Sendable () -> SpriteView.Options, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.init()", "SpriteView.Options", "{ SpriteView.Options() } as @Sendable () -> SpriteView.Options", { SpriteView.Options() } as @Sendable () -> SpriteView.Options, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.init(rawValue:Int)", "SpriteView.Options", "{ SpriteView.Options(rawValue: $0) } as @Sendable (Int) -> SpriteView.Options", { SpriteView.Options(rawValue: $0) } as @Sendable (Int) -> SpriteView.Options, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.intersection(SpriteView.Options,SpriteView.Options)", "SpriteView.Options", "{ $0.intersection($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> SpriteView.Options", { $0.intersection($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> SpriteView.Options, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.isDisjoint(SpriteView.Options,SpriteView.Options)", "Bool", "{ $0.isDisjoint(with: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool", { $0.isDisjoint(with: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.isEmpty(SpriteView.Options)", "Bool", "{ $0.isEmpty } as @Sendable (SpriteView.Options) -> Bool", { $0.isEmpty } as @Sendable (SpriteView.Options) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.isStrictSubset(SpriteView.Options,SpriteView.Options)", "Bool", "{ $0.isStrictSubset(of: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool", { $0.isStrictSubset(of: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.isStrictSuperset(SpriteView.Options,SpriteView.Options)", "Bool", "{ $0.isStrictSuperset(of: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool", { $0.isStrictSuperset(of: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.isSubset(SpriteView.Options,SpriteView.Options)", "Bool", "{ $0.isSubset(of: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool", { $0.isSubset(of: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.isSuperset(SpriteView.Options,SpriteView.Options)", "Bool", "{ $0.isSuperset(of: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool", { $0.isSuperset(of: $1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.rawValue(SpriteView.Options)", "Int", "{ $0.rawValue } as @Sendable (SpriteView.Options) -> Int", { $0.rawValue } as @Sendable (SpriteView.Options) -> Int, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.shouldCullNonVisibleNodes()", "SpriteView.Options", "{ SpriteView.Options.shouldCullNonVisibleNodes } as @Sendable () -> SpriteView.Options", { SpriteView.Options.shouldCullNonVisibleNodes } as @Sendable () -> SpriteView.Options, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.subtracting(SpriteView.Options,SpriteView.Options)", "SpriteView.Options", "{ $0.subtracting($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> SpriteView.Options", { $0.subtracting($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> SpriteView.Options, зависимости: ["SwiftUI"])
    }

    private mutating func часть240() {
        добавить("SpriteKit.SpriteView.Options.symmetricDifference(SpriteView.Options,SpriteView.Options)", "SpriteView.Options", "{ $0.symmetricDifference($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> SpriteView.Options", { $0.symmetricDifference($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> SpriteView.Options, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.union(SpriteView.Options,SpriteView.Options)", "SpriteView.Options", "{ $0.union($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> SpriteView.Options", { $0.union($1) } as @Sendable (SpriteView.Options, SpriteView.Options) -> SpriteView.Options, зависимости: ["SwiftUI"])
        добавитьИзменение("Swift.Array<Int>.append(Array<Int>,Int) mutating", "Void", "{ $0.append($1) } as @Sendable (inout Array<Int>, Int) -> Void", { $0.append($1) } as @Sendable (inout Array<Int>, Int) -> Void)
        добавить("Swift.Array<Int>.contains(Array<Int>,Int)", "Bool", "{ $0.contains($1) } as @Sendable (Array<Int>, Int) -> Bool", { $0.contains($1) } as @Sendable (Array<Int>, Int) -> Bool)
        добавить("Swift.Array<Int>.count(Array<Int>)", "Int", "{ $0.count } as @Sendable (Array<Int>) -> Int", { $0.count } as @Sendable (Array<Int>) -> Int)
        добавить("Swift.Array<Int>.first(Array<Int>)", "Int?", "{ $0.first } as @Sendable (Array<Int>) -> Int?", { $0.first } as @Sendable (Array<Int>) -> Int?)
        добавить("Swift.Array<Int>.init()", "Array<Int>", "{ Array<Int>() } as @Sendable () -> Array<Int>", { Array<Int>() } as @Sendable () -> Array<Int>)
        добавить("Swift.Array<Int>.isEmpty(Array<Int>)", "Bool", "{ $0.isEmpty } as @Sendable (Array<Int>) -> Bool", { $0.isEmpty } as @Sendable (Array<Int>) -> Bool)
        добавить("Swift.Array<Int>.last(Array<Int>)", "Int?", "{ $0.last } as @Sendable (Array<Int>) -> Int?", { $0.last } as @Sendable (Array<Int>) -> Int?)
        добавить("Swift.Array<Int>.max(Array<Int>)", "Int?", "{ $0.max() } as @Sendable (Array<Int>) -> Int?", { $0.max() } as @Sendable (Array<Int>) -> Int?)
        добавить("Swift.Array<Int>.min(Array<Int>)", "Int?", "{ $0.min() } as @Sendable (Array<Int>) -> Int?", { $0.min() } as @Sendable (Array<Int>) -> Int?)
        добавитьИзменение("Swift.Array<Int>.popLast(Array<Int>) mutating", "Int?", "{ $0.popLast() } as @Sendable (inout Array<Int>) -> Int?", { $0.popLast() } as @Sendable (inout Array<Int>) -> Int?)
        добавитьИзменение("Swift.Array<Int>.reverse(Array<Int>) mutating", "Void", "{ $0.reverse() } as @Sendable (inout Array<Int>) -> Void", { $0.reverse() } as @Sendable (inout Array<Int>) -> Void)
        добавитьИзменение("Swift.Array<Int>.sort(Array<Int>) mutating", "Void", "{ $0.sort() } as @Sendable (inout Array<Int>) -> Void", { $0.sort() } as @Sendable (inout Array<Int>) -> Void)
        добавить("Swift.Array<Int>.sorted(Array<Int>)", "[Int]", "{ $0.sorted() } as @Sendable (Array<Int>) -> [Int]", { $0.sorted() } as @Sendable (Array<Int>) -> [Int])
        добавить("Swift.Bool.description(Bool)", "String", "{ $0.description } as @Sendable (Bool) -> String", { $0.description } as @Sendable (Bool) -> String)
        добавить("Swift.Bool.init()", "Bool", "{ Bool() } as @Sendable () -> Bool", { Bool() } as @Sendable () -> Bool)
        добавить("Swift.Bool.init(Bool)", "Bool", "{ Bool($0) } as @Sendable (Bool) -> Bool", { Bool($0) } as @Sendable (Bool) -> Bool)
        добавить("Swift.Bool.init(String)", "Bool?", "{ Bool($0) } as @Sendable (String) -> Bool?", { Bool($0) } as @Sendable (String) -> Bool?)
        добавить("Swift.Bool.init(booleanLiteral:Bool)", "Bool", "{ Bool(booleanLiteral: $0) } as @Sendable (Bool) -> Bool", { Bool(booleanLiteral: $0) } as @Sendable (Bool) -> Bool)
        добавить("Swift.Dictionary<String,Int>.count(Dictionary<String,Int>)", "Int", "{ $0.count } as @Sendable (Dictionary<String,Int>) -> Int", { $0.count } as @Sendable (Dictionary<String,Int>) -> Int)
        добавить("Swift.Dictionary<String,Int>.init()", "Dictionary<String,Int>", "{ Dictionary<String,Int>() } as @Sendable () -> Dictionary<String,Int>", { Dictionary<String,Int>() } as @Sendable () -> Dictionary<String,Int>)
        добавить("Swift.Dictionary<String,Int>.isEmpty(Dictionary<String,Int>)", "Bool", "{ $0.isEmpty } as @Sendable (Dictionary<String,Int>) -> Bool", { $0.isEmpty } as @Sendable (Dictionary<String,Int>) -> Bool)
        добавить("Swift.Dictionary<String,Int>.subscript(Dictionary<String,Int>,String)", "Int?", "{ $0[$1] } as @Sendable (Dictionary<String,Int>, String) -> Int?", { $0[$1] } as @Sendable (Dictionary<String,Int>, String) -> Int?)
        добавить("Swift.Double.addingProduct(Double,Double,Double)", "Double", "{ $0.addingProduct($1, $2) } as @Sendable (Double, Double, Double) -> Double", { $0.addingProduct($1, $2) } as @Sendable (Double, Double, Double) -> Double)
        добавить("Swift.Double.advanced(Double,Double)", "Double", "{ $0.advanced(by: $1) } as @Sendable (Double, Double) -> Double", { $0.advanced(by: $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.binade(Double)", "Double", "{ $0.binade } as @Sendable (Double) -> Double", { $0.binade } as @Sendable (Double) -> Double)
        добавить("Swift.Double.bitPattern(Double)", "UInt64", "{ $0.bitPattern } as @Sendable (Double) -> UInt64", { $0.bitPattern } as @Sendable (Double) -> UInt64)
        добавить("Swift.Double.debugDescription(Double)", "String", "{ $0.debugDescription } as @Sendable (Double) -> String", { $0.debugDescription } as @Sendable (Double) -> String)
        добавить("Swift.Double.description(Double)", "String", "{ $0.description } as @Sendable (Double) -> String", { $0.description } as @Sendable (Double) -> String)
        добавить("Swift.Double.distance(Double,Double)", "Double", "{ $0.distance(to: $1) } as @Sendable (Double, Double) -> Double", { $0.distance(to: $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.exponent(Double)", "Int", "{ $0.exponent } as @Sendable (Double) -> Int", { $0.exponent } as @Sendable (Double) -> Int)
        добавить("Swift.Double.exponentBitCount()", "Int", "{ Double.exponentBitCount } as @Sendable () -> Int", { Double.exponentBitCount } as @Sendable () -> Int)
        добавить("Swift.Double.exponentBitPattern(Double)", "UInt", "{ $0.exponentBitPattern } as @Sendable (Double) -> UInt", { $0.exponentBitPattern } as @Sendable (Double) -> UInt)
        добавить("Swift.Double.greatestFiniteMagnitude()", "Double", "{ Double.greatestFiniteMagnitude } as @Sendable () -> Double", { Double.greatestFiniteMagnitude } as @Sendable () -> Double)
        добавить("Swift.Double.init()", "Double", "{ Double() } as @Sendable () -> Double", { Double() } as @Sendable () -> Double)
        добавить("Swift.Double.init(Double)", "Double", "{ Double($0) } as @Sendable (Double) -> Double", { Double($0) } as @Sendable (Double) -> Double)
        добавить("Swift.Double.init(Float)", "Double", "{ Double($0) } as @Sendable (Float) -> Double", { Double($0) } as @Sendable (Float) -> Double)
        #if arch(arm64)
        добавить("Swift.Double.init(Float16)", "Double", "{ Double($0) } as @Sendable (Float16) -> Double", { Double($0) } as @Sendable (Float16) -> Double)
        #endif
        добавить("Swift.Double.init(Int)", "Double", "{ Double($0) } as @Sendable (Int) -> Double", { Double($0) } as @Sendable (Int) -> Double)
        добавить("Swift.Double.init(bitPattern:UInt64)", "Double", "{ Double(bitPattern: $0) } as @Sendable (UInt64) -> Double", { Double(bitPattern: $0) } as @Sendable (UInt64) -> Double)
        добавить("Swift.Double.init(exactly:Double)", "Double?", "{ Double(exactly: $0) } as @Sendable (Double) -> Double?", { Double(exactly: $0) } as @Sendable (Double) -> Double?)
        добавить("Swift.Double.init(exactly:Float)", "Double?", "{ Double(exactly: $0) } as @Sendable (Float) -> Double?", { Double(exactly: $0) } as @Sendable (Float) -> Double?)
        #if arch(arm64)
        добавить("Swift.Double.init(exactly:Float16)", "Double?", "{ Double(exactly: $0) } as @Sendable (Float16) -> Double?", { Double(exactly: $0) } as @Sendable (Float16) -> Double?)
        #endif
        добавить("Swift.Double.init(floatLiteral:Double)", "Double", "{ Double(floatLiteral: $0) } as @Sendable (Double) -> Double", { Double(floatLiteral: $0) } as @Sendable (Double) -> Double)
        добавить("Swift.Double.init(integerLiteral:Int64)", "Double", "{ Double(integerLiteral: $0) } as @Sendable (Int64) -> Double", { Double(integerLiteral: $0) } as @Sendable (Int64) -> Double)
        добавить("Swift.Double.init(signOf:Double,magnitudeOf:Double)", "Double", "{ Double(signOf: $0, magnitudeOf: $1) } as @Sendable (Double, Double) -> Double", { Double(signOf: $0, magnitudeOf: $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.isCanonical(Double)", "Bool", "{ $0.isCanonical } as @Sendable (Double) -> Bool", { $0.isCanonical } as @Sendable (Double) -> Bool)
    }

    private mutating func часть288() {
        добавить("Swift.Double.isEqual(Double,Double)", "Bool", "{ $0.isEqual(to: $1) } as @Sendable (Double, Double) -> Bool", { $0.isEqual(to: $1) } as @Sendable (Double, Double) -> Bool)
        добавить("Swift.Double.isFinite(Double)", "Bool", "{ $0.isFinite } as @Sendable (Double) -> Bool", { $0.isFinite } as @Sendable (Double) -> Bool)
        добавить("Swift.Double.isInfinite(Double)", "Bool", "{ $0.isInfinite } as @Sendable (Double) -> Bool", { $0.isInfinite } as @Sendable (Double) -> Bool)
        добавить("Swift.Double.isLess(Double,Double)", "Bool", "{ $0.isLess(than: $1) } as @Sendable (Double, Double) -> Bool", { $0.isLess(than: $1) } as @Sendable (Double, Double) -> Bool)
        добавить("Swift.Double.isLessThanOrEqualTo(Double,Double)", "Bool", "{ $0.isLessThanOrEqualTo($1) } as @Sendable (Double, Double) -> Bool", { $0.isLessThanOrEqualTo($1) } as @Sendable (Double, Double) -> Bool)
        добавить("Swift.Double.isNaN(Double)", "Bool", "{ $0.isNaN } as @Sendable (Double) -> Bool", { $0.isNaN } as @Sendable (Double) -> Bool)
        добавить("Swift.Double.isNormal(Double)", "Bool", "{ $0.isNormal } as @Sendable (Double) -> Bool", { $0.isNormal } as @Sendable (Double) -> Bool)
        добавить("Swift.Double.isSignalingNaN(Double)", "Bool", "{ $0.isSignalingNaN } as @Sendable (Double) -> Bool", { $0.isSignalingNaN } as @Sendable (Double) -> Bool)
        добавить("Swift.Double.isSubnormal(Double)", "Bool", "{ $0.isSubnormal } as @Sendable (Double) -> Bool", { $0.isSubnormal } as @Sendable (Double) -> Bool)
        добавить("Swift.Double.isTotallyOrdered(Double,Double)", "Bool", "{ $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Double, Double) -> Bool", { $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Double, Double) -> Bool)
        добавить("Swift.Double.isZero(Double)", "Bool", "{ $0.isZero } as @Sendable (Double) -> Bool", { $0.isZero } as @Sendable (Double) -> Bool)
        добавить("Swift.Double.leastNonzeroMagnitude()", "Double", "{ Double.leastNonzeroMagnitude } as @Sendable () -> Double", { Double.leastNonzeroMagnitude } as @Sendable () -> Double)
        добавить("Swift.Double.leastNormalMagnitude()", "Double", "{ Double.leastNormalMagnitude } as @Sendable () -> Double", { Double.leastNormalMagnitude } as @Sendable () -> Double)
        добавить("Swift.Double.magnitude(Double)", "Double", "{ $0.magnitude } as @Sendable (Double) -> Double", { $0.magnitude } as @Sendable (Double) -> Double)
        добавить("Swift.Double.maximum(Double,Double)", "Double", "{ Double.maximum($0, $1) } as @Sendable (Double, Double) -> Double", { Double.maximum($0, $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.maximumMagnitude(Double,Double)", "Double", "{ Double.maximumMagnitude($0, $1) } as @Sendable (Double, Double) -> Double", { Double.maximumMagnitude($0, $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.minimum(Double,Double)", "Double", "{ Double.minimum($0, $1) } as @Sendable (Double, Double) -> Double", { Double.minimum($0, $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.minimumMagnitude(Double,Double)", "Double", "{ Double.minimumMagnitude($0, $1) } as @Sendable (Double, Double) -> Double", { Double.minimumMagnitude($0, $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.nextDown(Double)", "Double", "{ $0.nextDown } as @Sendable (Double) -> Double", { $0.nextDown } as @Sendable (Double) -> Double)
        добавить("Swift.Double.nextUp(Double)", "Double", "{ $0.nextUp } as @Sendable (Double) -> Double", { $0.nextUp } as @Sendable (Double) -> Double)
        добавить("Swift.Double.pi()", "Double", "{ Double.pi } as @Sendable () -> Double", { Double.pi } as @Sendable () -> Double)
        добавить("Swift.Double.radix()", "Int", "{ Double.radix } as @Sendable () -> Int", { Double.radix } as @Sendable () -> Int)
        добавить("Swift.Double.remainder(Double,Double)", "Double", "{ $0.remainder(dividingBy: $1) } as @Sendable (Double, Double) -> Double", { $0.remainder(dividingBy: $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.rounded(Double)", "Double", "{ $0.rounded() } as @Sendable (Double) -> Double", { $0.rounded() } as @Sendable (Double) -> Double)
        добавить("Swift.Double.rounded(Double,FloatingPointRoundingRule)", "Double", "{ $0.rounded($1) } as @Sendable (Double, FloatingPointRoundingRule) -> Double", { $0.rounded($1) } as @Sendable (Double, FloatingPointRoundingRule) -> Double)
        добавить("Swift.Double.significand(Double)", "Double", "{ $0.significand } as @Sendable (Double) -> Double", { $0.significand } as @Sendable (Double) -> Double)
        добавить("Swift.Double.significandBitCount()", "Int", "{ Double.significandBitCount } as @Sendable () -> Int", { Double.significandBitCount } as @Sendable () -> Int)
        добавить("Swift.Double.significandBitPattern(Double)", "UInt64", "{ $0.significandBitPattern } as @Sendable (Double) -> UInt64", { $0.significandBitPattern } as @Sendable (Double) -> UInt64)
        добавить("Swift.Double.significandWidth(Double)", "Int", "{ $0.significandWidth } as @Sendable (Double) -> Int", { $0.significandWidth } as @Sendable (Double) -> Int)
        добавить("Swift.Double.squareRoot(Double)", "Double", "{ $0.squareRoot() } as @Sendable (Double) -> Double", { $0.squareRoot() } as @Sendable (Double) -> Double)
        добавить("Swift.Double.truncatingRemainder(Double,Double)", "Double", "{ $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Double, Double) -> Double", { $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Double, Double) -> Double)
        добавить("Swift.Double.ulp(Double)", "Double", "{ $0.ulp } as @Sendable (Double) -> Double", { $0.ulp } as @Sendable (Double) -> Double)
        добавить("Swift.Double.ulpOfOne()", "Double", "{ Double.ulpOfOne } as @Sendable () -> Double", { Double.ulpOfOne } as @Sendable () -> Double)
        добавить("Swift.Double.zero()", "Double", "{ Double.zero } as @Sendable () -> Double", { Double.zero } as @Sendable () -> Double)
        добавить("Swift.Float.addingProduct(Float,Float,Float)", "Float", "{ $0.addingProduct($1, $2) } as @Sendable (Float, Float, Float) -> Float", { $0.addingProduct($1, $2) } as @Sendable (Float, Float, Float) -> Float)
        добавить("Swift.Float.advanced(Float,Float)", "Float", "{ $0.advanced(by: $1) } as @Sendable (Float, Float) -> Float", { $0.advanced(by: $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.binade(Float)", "Float", "{ $0.binade } as @Sendable (Float) -> Float", { $0.binade } as @Sendable (Float) -> Float)
        добавить("Swift.Float.bitPattern(Float)", "UInt32", "{ $0.bitPattern } as @Sendable (Float) -> UInt32", { $0.bitPattern } as @Sendable (Float) -> UInt32)
        добавить("Swift.Float.debugDescription(Float)", "String", "{ $0.debugDescription } as @Sendable (Float) -> String", { $0.debugDescription } as @Sendable (Float) -> String)
        добавить("Swift.Float.description(Float)", "String", "{ $0.description } as @Sendable (Float) -> String", { $0.description } as @Sendable (Float) -> String)
        добавить("Swift.Float.distance(Float,Float)", "Float", "{ $0.distance(to: $1) } as @Sendable (Float, Float) -> Float", { $0.distance(to: $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.exponent(Float)", "Int", "{ $0.exponent } as @Sendable (Float) -> Int", { $0.exponent } as @Sendable (Float) -> Int)
        добавить("Swift.Float.exponentBitCount()", "Int", "{ Float.exponentBitCount } as @Sendable () -> Int", { Float.exponentBitCount } as @Sendable () -> Int)
        добавить("Swift.Float.exponentBitPattern(Float)", "UInt", "{ $0.exponentBitPattern } as @Sendable (Float) -> UInt", { $0.exponentBitPattern } as @Sendable (Float) -> UInt)
        добавить("Swift.Float.greatestFiniteMagnitude()", "Float", "{ Float.greatestFiniteMagnitude } as @Sendable () -> Float", { Float.greatestFiniteMagnitude } as @Sendable () -> Float)
        добавить("Swift.Float.init()", "Float", "{ Float() } as @Sendable () -> Float", { Float() } as @Sendable () -> Float)
        добавить("Swift.Float.init(Double)", "Float", "{ Float($0) } as @Sendable (Double) -> Float", { Float($0) } as @Sendable (Double) -> Float)
        добавить("Swift.Float.init(Float)", "Float", "{ Float($0) } as @Sendable (Float) -> Float", { Float($0) } as @Sendable (Float) -> Float)
    }

    private mutating func часть336() {
        #if arch(arm64)
        добавить("Swift.Float.init(Float16)", "Float", "{ Float($0) } as @Sendable (Float16) -> Float", { Float($0) } as @Sendable (Float16) -> Float)
        #endif
        добавить("Swift.Float.init(Int)", "Float", "{ Float($0) } as @Sendable (Int) -> Float", { Float($0) } as @Sendable (Int) -> Float)
        добавить("Swift.Float.init(bitPattern:UInt32)", "Float", "{ Float(bitPattern: $0) } as @Sendable (UInt32) -> Float", { Float(bitPattern: $0) } as @Sendable (UInt32) -> Float)
        добавить("Swift.Float.init(exactly:Double)", "Float?", "{ Float(exactly: $0) } as @Sendable (Double) -> Float?", { Float(exactly: $0) } as @Sendable (Double) -> Float?)
        добавить("Swift.Float.init(exactly:Float)", "Float?", "{ Float(exactly: $0) } as @Sendable (Float) -> Float?", { Float(exactly: $0) } as @Sendable (Float) -> Float?)
        #if arch(arm64)
        добавить("Swift.Float.init(exactly:Float16)", "Float?", "{ Float(exactly: $0) } as @Sendable (Float16) -> Float?", { Float(exactly: $0) } as @Sendable (Float16) -> Float?)
        #endif
        добавить("Swift.Float.init(floatLiteral:Float)", "Float", "{ Float(floatLiteral: $0) } as @Sendable (Float) -> Float", { Float(floatLiteral: $0) } as @Sendable (Float) -> Float)
        добавить("Swift.Float.init(integerLiteral:Int64)", "Float", "{ Float(integerLiteral: $0) } as @Sendable (Int64) -> Float", { Float(integerLiteral: $0) } as @Sendable (Int64) -> Float)
        добавить("Swift.Float.init(signOf:Float,magnitudeOf:Float)", "Float", "{ Float(signOf: $0, magnitudeOf: $1) } as @Sendable (Float, Float) -> Float", { Float(signOf: $0, magnitudeOf: $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.isCanonical(Float)", "Bool", "{ $0.isCanonical } as @Sendable (Float) -> Bool", { $0.isCanonical } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isEqual(Float,Float)", "Bool", "{ $0.isEqual(to: $1) } as @Sendable (Float, Float) -> Bool", { $0.isEqual(to: $1) } as @Sendable (Float, Float) -> Bool)
        добавить("Swift.Float.isFinite(Float)", "Bool", "{ $0.isFinite } as @Sendable (Float) -> Bool", { $0.isFinite } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isInfinite(Float)", "Bool", "{ $0.isInfinite } as @Sendable (Float) -> Bool", { $0.isInfinite } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isLess(Float,Float)", "Bool", "{ $0.isLess(than: $1) } as @Sendable (Float, Float) -> Bool", { $0.isLess(than: $1) } as @Sendable (Float, Float) -> Bool)
        добавить("Swift.Float.isLessThanOrEqualTo(Float,Float)", "Bool", "{ $0.isLessThanOrEqualTo($1) } as @Sendable (Float, Float) -> Bool", { $0.isLessThanOrEqualTo($1) } as @Sendable (Float, Float) -> Bool)
        добавить("Swift.Float.isNaN(Float)", "Bool", "{ $0.isNaN } as @Sendable (Float) -> Bool", { $0.isNaN } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isNormal(Float)", "Bool", "{ $0.isNormal } as @Sendable (Float) -> Bool", { $0.isNormal } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isSignalingNaN(Float)", "Bool", "{ $0.isSignalingNaN } as @Sendable (Float) -> Bool", { $0.isSignalingNaN } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isSubnormal(Float)", "Bool", "{ $0.isSubnormal } as @Sendable (Float) -> Bool", { $0.isSubnormal } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.isTotallyOrdered(Float,Float)", "Bool", "{ $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Float, Float) -> Bool", { $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Float, Float) -> Bool)
        добавить("Swift.Float.isZero(Float)", "Bool", "{ $0.isZero } as @Sendable (Float) -> Bool", { $0.isZero } as @Sendable (Float) -> Bool)
        добавить("Swift.Float.leastNonzeroMagnitude()", "Float", "{ Float.leastNonzeroMagnitude } as @Sendable () -> Float", { Float.leastNonzeroMagnitude } as @Sendable () -> Float)
        добавить("Swift.Float.leastNormalMagnitude()", "Float", "{ Float.leastNormalMagnitude } as @Sendable () -> Float", { Float.leastNormalMagnitude } as @Sendable () -> Float)
        добавить("Swift.Float.magnitude(Float)", "Float", "{ $0.magnitude } as @Sendable (Float) -> Float", { $0.magnitude } as @Sendable (Float) -> Float)
        добавить("Swift.Float.maximum(Float,Float)", "Float", "{ Float.maximum($0, $1) } as @Sendable (Float, Float) -> Float", { Float.maximum($0, $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.maximumMagnitude(Float,Float)", "Float", "{ Float.maximumMagnitude($0, $1) } as @Sendable (Float, Float) -> Float", { Float.maximumMagnitude($0, $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.minimum(Float,Float)", "Float", "{ Float.minimum($0, $1) } as @Sendable (Float, Float) -> Float", { Float.minimum($0, $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.minimumMagnitude(Float,Float)", "Float", "{ Float.minimumMagnitude($0, $1) } as @Sendable (Float, Float) -> Float", { Float.minimumMagnitude($0, $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.nextDown(Float)", "Float", "{ $0.nextDown } as @Sendable (Float) -> Float", { $0.nextDown } as @Sendable (Float) -> Float)
        добавить("Swift.Float.nextUp(Float)", "Float", "{ $0.nextUp } as @Sendable (Float) -> Float", { $0.nextUp } as @Sendable (Float) -> Float)
        добавить("Swift.Float.pi()", "Float", "{ Float.pi } as @Sendable () -> Float", { Float.pi } as @Sendable () -> Float)
        добавить("Swift.Float.radix()", "Int", "{ Float.radix } as @Sendable () -> Int", { Float.radix } as @Sendable () -> Int)
        добавить("Swift.Float.remainder(Float,Float)", "Float", "{ $0.remainder(dividingBy: $1) } as @Sendable (Float, Float) -> Float", { $0.remainder(dividingBy: $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.rounded(Float)", "Float", "{ $0.rounded() } as @Sendable (Float) -> Float", { $0.rounded() } as @Sendable (Float) -> Float)
        добавить("Swift.Float.rounded(Float,FloatingPointRoundingRule)", "Float", "{ $0.rounded($1) } as @Sendable (Float, FloatingPointRoundingRule) -> Float", { $0.rounded($1) } as @Sendable (Float, FloatingPointRoundingRule) -> Float)
        добавить("Swift.Float.significand(Float)", "Float", "{ $0.significand } as @Sendable (Float) -> Float", { $0.significand } as @Sendable (Float) -> Float)
        добавить("Swift.Float.significandBitCount()", "Int", "{ Float.significandBitCount } as @Sendable () -> Int", { Float.significandBitCount } as @Sendable () -> Int)
        добавить("Swift.Float.significandBitPattern(Float)", "UInt32", "{ $0.significandBitPattern } as @Sendable (Float) -> UInt32", { $0.significandBitPattern } as @Sendable (Float) -> UInt32)
        добавить("Swift.Float.significandWidth(Float)", "Int", "{ $0.significandWidth } as @Sendable (Float) -> Int", { $0.significandWidth } as @Sendable (Float) -> Int)
        добавить("Swift.Float.squareRoot(Float)", "Float", "{ $0.squareRoot() } as @Sendable (Float) -> Float", { $0.squareRoot() } as @Sendable (Float) -> Float)
        добавить("Swift.Float.truncatingRemainder(Float,Float)", "Float", "{ $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Float, Float) -> Float", { $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Float, Float) -> Float)
        добавить("Swift.Float.ulp(Float)", "Float", "{ $0.ulp } as @Sendable (Float) -> Float", { $0.ulp } as @Sendable (Float) -> Float)
        добавить("Swift.Float.ulpOfOne()", "Float", "{ Float.ulpOfOne } as @Sendable () -> Float", { Float.ulpOfOne } as @Sendable () -> Float)
        добавить("Swift.Float.zero()", "Float", "{ Float.zero } as @Sendable () -> Float", { Float.zero } as @Sendable () -> Float)
        #if arch(arm64)
        добавить("Swift.Float16.addingProduct(Float16,Float16,Float16)", "Float16", "{ $0.addingProduct($1, $2) } as @Sendable (Float16, Float16, Float16) -> Float16", { $0.addingProduct($1, $2) } as @Sendable (Float16, Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.advanced(Float16,Float16)", "Float16", "{ $0.advanced(by: $1) } as @Sendable (Float16, Float16) -> Float16", { $0.advanced(by: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.binade(Float16)", "Float16", "{ $0.binade } as @Sendable (Float16) -> Float16", { $0.binade } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.bitPattern(Float16)", "UInt16", "{ $0.bitPattern } as @Sendable (Float16) -> UInt16", { $0.bitPattern } as @Sendable (Float16) -> UInt16)
        #endif
    }

    private mutating func часть384() {
        #if arch(arm64)
        добавить("Swift.Float16.debugDescription(Float16)", "String", "{ $0.debugDescription } as @Sendable (Float16) -> String", { $0.debugDescription } as @Sendable (Float16) -> String)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.description(Float16)", "String", "{ $0.description } as @Sendable (Float16) -> String", { $0.description } as @Sendable (Float16) -> String)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.distance(Float16,Float16)", "Float16", "{ $0.distance(to: $1) } as @Sendable (Float16, Float16) -> Float16", { $0.distance(to: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.exponent(Float16)", "Int", "{ $0.exponent } as @Sendable (Float16) -> Int", { $0.exponent } as @Sendable (Float16) -> Int)
        #endif
        добавить("Swift.Float16.exponentBitCount()", "Int", "{ Float16.exponentBitCount } as @Sendable () -> Int", { Float16.exponentBitCount } as @Sendable () -> Int)
        #if arch(arm64)
        добавить("Swift.Float16.exponentBitPattern(Float16)", "UInt", "{ $0.exponentBitPattern } as @Sendable (Float16) -> UInt", { $0.exponentBitPattern } as @Sendable (Float16) -> UInt)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.greatestFiniteMagnitude()", "Float16", "{ Float16.greatestFiniteMagnitude } as @Sendable () -> Float16", { Float16.greatestFiniteMagnitude } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init()", "Float16", "{ Float16() } as @Sendable () -> Float16", { Float16() } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Double)", "Float16", "{ Float16($0) } as @Sendable (Double) -> Float16", { Float16($0) } as @Sendable (Double) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Float)", "Float16", "{ Float16($0) } as @Sendable (Float) -> Float16", { Float16($0) } as @Sendable (Float) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Float16)", "Float16", "{ Float16($0) } as @Sendable (Float16) -> Float16", { Float16($0) } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(Int)", "Float16", "{ Float16($0) } as @Sendable (Int) -> Float16", { Float16($0) } as @Sendable (Int) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(bitPattern:UInt16)", "Float16", "{ Float16(bitPattern: $0) } as @Sendable (UInt16) -> Float16", { Float16(bitPattern: $0) } as @Sendable (UInt16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(exactly:Double)", "Float16?", "{ Float16(exactly: $0) } as @Sendable (Double) -> Float16?", { Float16(exactly: $0) } as @Sendable (Double) -> Float16?)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(exactly:Float)", "Float16?", "{ Float16(exactly: $0) } as @Sendable (Float) -> Float16?", { Float16(exactly: $0) } as @Sendable (Float) -> Float16?)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(exactly:Float16)", "Float16?", "{ Float16(exactly: $0) } as @Sendable (Float16) -> Float16?", { Float16(exactly: $0) } as @Sendable (Float16) -> Float16?)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(floatLiteral:Float16)", "Float16", "{ Float16(floatLiteral: $0) } as @Sendable (Float16) -> Float16", { Float16(floatLiteral: $0) } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(integerLiteral:Int64)", "Float16", "{ Float16(integerLiteral: $0) } as @Sendable (Int64) -> Float16", { Float16(integerLiteral: $0) } as @Sendable (Int64) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.init(signOf:Float16,magnitudeOf:Float16)", "Float16", "{ Float16(signOf: $0, magnitudeOf: $1) } as @Sendable (Float16, Float16) -> Float16", { Float16(signOf: $0, magnitudeOf: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isCanonical(Float16)", "Bool", "{ $0.isCanonical } as @Sendable (Float16) -> Bool", { $0.isCanonical } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isEqual(Float16,Float16)", "Bool", "{ $0.isEqual(to: $1) } as @Sendable (Float16, Float16) -> Bool", { $0.isEqual(to: $1) } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isFinite(Float16)", "Bool", "{ $0.isFinite } as @Sendable (Float16) -> Bool", { $0.isFinite } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isInfinite(Float16)", "Bool", "{ $0.isInfinite } as @Sendable (Float16) -> Bool", { $0.isInfinite } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isLess(Float16,Float16)", "Bool", "{ $0.isLess(than: $1) } as @Sendable (Float16, Float16) -> Bool", { $0.isLess(than: $1) } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isLessThanOrEqualTo(Float16,Float16)", "Bool", "{ $0.isLessThanOrEqualTo($1) } as @Sendable (Float16, Float16) -> Bool", { $0.isLessThanOrEqualTo($1) } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isNaN(Float16)", "Bool", "{ $0.isNaN } as @Sendable (Float16) -> Bool", { $0.isNaN } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isNormal(Float16)", "Bool", "{ $0.isNormal } as @Sendable (Float16) -> Bool", { $0.isNormal } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isSignalingNaN(Float16)", "Bool", "{ $0.isSignalingNaN } as @Sendable (Float16) -> Bool", { $0.isSignalingNaN } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isSubnormal(Float16)", "Bool", "{ $0.isSubnormal } as @Sendable (Float16) -> Bool", { $0.isSubnormal } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isTotallyOrdered(Float16,Float16)", "Bool", "{ $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Float16, Float16) -> Bool", { $0.isTotallyOrdered(belowOrEqualTo: $1) } as @Sendable (Float16, Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.isZero(Float16)", "Bool", "{ $0.isZero } as @Sendable (Float16) -> Bool", { $0.isZero } as @Sendable (Float16) -> Bool)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.leastNonzeroMagnitude()", "Float16", "{ Float16.leastNonzeroMagnitude } as @Sendable () -> Float16", { Float16.leastNonzeroMagnitude } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.leastNormalMagnitude()", "Float16", "{ Float16.leastNormalMagnitude } as @Sendable () -> Float16", { Float16.leastNormalMagnitude } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.magnitude(Float16)", "Float16", "{ $0.magnitude } as @Sendable (Float16) -> Float16", { $0.magnitude } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.maximum(Float16,Float16)", "Float16", "{ Float16.maximum($0, $1) } as @Sendable (Float16, Float16) -> Float16", { Float16.maximum($0, $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.maximumMagnitude(Float16,Float16)", "Float16", "{ Float16.maximumMagnitude($0, $1) } as @Sendable (Float16, Float16) -> Float16", { Float16.maximumMagnitude($0, $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.minimum(Float16,Float16)", "Float16", "{ Float16.minimum($0, $1) } as @Sendable (Float16, Float16) -> Float16", { Float16.minimum($0, $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.minimumMagnitude(Float16,Float16)", "Float16", "{ Float16.minimumMagnitude($0, $1) } as @Sendable (Float16, Float16) -> Float16", { Float16.minimumMagnitude($0, $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.nextDown(Float16)", "Float16", "{ $0.nextDown } as @Sendable (Float16) -> Float16", { $0.nextDown } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.nextUp(Float16)", "Float16", "{ $0.nextUp } as @Sendable (Float16) -> Float16", { $0.nextUp } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.pi()", "Float16", "{ Float16.pi } as @Sendable () -> Float16", { Float16.pi } as @Sendable () -> Float16)
        #endif
        добавить("Swift.Float16.radix()", "Int", "{ Float16.radix } as @Sendable () -> Int", { Float16.radix } as @Sendable () -> Int)
        #if arch(arm64)
        добавить("Swift.Float16.remainder(Float16,Float16)", "Float16", "{ $0.remainder(dividingBy: $1) } as @Sendable (Float16, Float16) -> Float16", { $0.remainder(dividingBy: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.rounded(Float16)", "Float16", "{ $0.rounded() } as @Sendable (Float16) -> Float16", { $0.rounded() } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.rounded(Float16,FloatingPointRoundingRule)", "Float16", "{ $0.rounded($1) } as @Sendable (Float16, FloatingPointRoundingRule) -> Float16", { $0.rounded($1) } as @Sendable (Float16, FloatingPointRoundingRule) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.significand(Float16)", "Float16", "{ $0.significand } as @Sendable (Float16) -> Float16", { $0.significand } as @Sendable (Float16) -> Float16)
        #endif
        добавить("Swift.Float16.significandBitCount()", "Int", "{ Float16.significandBitCount } as @Sendable () -> Int", { Float16.significandBitCount } as @Sendable () -> Int)
        #if arch(arm64)
        добавить("Swift.Float16.significandBitPattern(Float16)", "UInt16", "{ $0.significandBitPattern } as @Sendable (Float16) -> UInt16", { $0.significandBitPattern } as @Sendable (Float16) -> UInt16)
        #endif
    }

    private mutating func часть432() {
        #if arch(arm64)
        добавить("Swift.Float16.significandWidth(Float16)", "Int", "{ $0.significandWidth } as @Sendable (Float16) -> Int", { $0.significandWidth } as @Sendable (Float16) -> Int)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.squareRoot(Float16)", "Float16", "{ $0.squareRoot() } as @Sendable (Float16) -> Float16", { $0.squareRoot() } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.truncatingRemainder(Float16,Float16)", "Float16", "{ $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Float16, Float16) -> Float16", { $0.truncatingRemainder(dividingBy: $1) } as @Sendable (Float16, Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.ulp(Float16)", "Float16", "{ $0.ulp } as @Sendable (Float16) -> Float16", { $0.ulp } as @Sendable (Float16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.ulpOfOne()", "Float16", "{ Float16.ulpOfOne } as @Sendable () -> Float16", { Float16.ulpOfOne } as @Sendable () -> Float16)
        #endif
        #if arch(arm64)
        добавить("Swift.Float16.zero()", "Float16", "{ Float16.zero } as @Sendable () -> Float16", { Float16.zero } as @Sendable () -> Float16)
        #endif
        добавить("Swift.FloatingPointRoundingRule.awayFromZero()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.awayFromZero } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.awayFromZero } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.down()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.down } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.down } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.toNearestOrAwayFromZero()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.toNearestOrAwayFromZero } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.toNearestOrAwayFromZero } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.toNearestOrEven()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.toNearestOrEven } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.toNearestOrEven } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.towardZero()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.towardZero } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.towardZero } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.FloatingPointRoundingRule.up()", "FloatingPointRoundingRule", "{ FloatingPointRoundingRule.up } as @Sendable () -> FloatingPointRoundingRule", { FloatingPointRoundingRule.up } as @Sendable () -> FloatingPointRoundingRule)
        добавить("Swift.Int.!=(Int,Int)", "Bool", "{ $0 != $1 } as @Sendable (Int, Int) -> Bool", { $0 != $1 } as @Sendable (Int, Int) -> Bool)
        добавить("Swift.Int.%(Int,Int)", "Int", "{ $0 % $1 } as @Sendable (Int, Int) -> Int", { $0 % $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.%=(Int,Int) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout Int, Int) -> Void", { $0 %= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.&(Int,Int)", "Int", "{ $0 & $1 } as @Sendable (Int, Int) -> Int", { $0 & $1 } as @Sendable (Int, Int) -> Int)
        добавить("Swift.Int.&*(Int,Int)", "Int", "{ $0 &* $1 } as @Sendable (Int, Int) -> Int", { $0 &* $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.&*=(Int,Int) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout Int, Int) -> Void", { $0 &*= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.&+(Int,Int)", "Int", "{ $0 &+ $1 } as @Sendable (Int, Int) -> Int", { $0 &+ $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.&+=(Int,Int) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout Int, Int) -> Void", { $0 &+= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.&-(Int,Int)", "Int", "{ $0 &- $1 } as @Sendable (Int, Int) -> Int", { $0 &- $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.&-=(Int,Int) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout Int, Int) -> Void", { $0 &-= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.&<<(Int,Int)", "Int", "{ $0 &<< $1 } as @Sendable (Int, Int) -> Int", { $0 &<< $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.&<<=(Int,Int) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout Int, Int) -> Void", { $0 &<<= $1 } as @Sendable (inout Int, Int) -> Void)
        добавитьИзменение("Swift.Int.&=(Int,Int) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout Int, Int) -> Void", { $0 &= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.&>>(Int,Int)", "Int", "{ $0 &>> $1 } as @Sendable (Int, Int) -> Int", { $0 &>> $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.&>>=(Int,Int) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout Int, Int) -> Void", { $0 &>>= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.*(Int,Int)", "Int", "{ $0 * $1 } as @Sendable (Int, Int) -> Int", { $0 * $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.*=(Int,Int) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout Int, Int) -> Void", { $0 *= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.+(Int)", "Int", "{ +$0 } as @Sendable (Int) -> Int", { +$0 } as @Sendable (Int) -> Int)
        добавить("Swift.Int.+(Int,Int)", "Int", "{ $0 + $1 } as @Sendable (Int, Int) -> Int", { $0 + $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.+=(Int,Int) mutating", "Void", "{ $0 += $1 } as @Sendable (inout Int, Int) -> Void", { $0 += $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.-(Int)", "Int", "{ -$0 } as @Sendable (Int) -> Int", { -$0 } as @Sendable (Int) -> Int)
        добавить("Swift.Int.-(Int,Int)", "Int", "{ $0 - $1 } as @Sendable (Int, Int) -> Int", { $0 - $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.-=(Int,Int) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout Int, Int) -> Void", { $0 -= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int./(Int,Int)", "Int", "{ $0 / $1 } as @Sendable (Int, Int) -> Int", { $0 / $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int./=(Int,Int) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout Int, Int) -> Void", { $0 /= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.<(Int,Int)", "Bool", "{ $0 < $1 } as @Sendable (Int, Int) -> Bool", { $0 < $1 } as @Sendable (Int, Int) -> Bool)
        добавить("Swift.Int.<=(Int,Int)", "Bool", "{ $0 <= $1 } as @Sendable (Int, Int) -> Bool", { $0 <= $1 } as @Sendable (Int, Int) -> Bool)
        добавить("Swift.Int.==(Int,Int)", "Bool", "{ $0 == $1 } as @Sendable (Int, Int) -> Bool", { $0 == $1 } as @Sendable (Int, Int) -> Bool)
        добавить("Swift.Int.>(Int,Int)", "Bool", "{ $0 > $1 } as @Sendable (Int, Int) -> Bool", { $0 > $1 } as @Sendable (Int, Int) -> Bool)
        добавить("Swift.Int.>=(Int,Int)", "Bool", "{ $0 >= $1 } as @Sendable (Int, Int) -> Bool", { $0 >= $1 } as @Sendable (Int, Int) -> Bool)
        добавить("Swift.Int.^(Int,Int)", "Int", "{ $0 ^ $1 } as @Sendable (Int, Int) -> Int", { $0 ^ $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.^=(Int,Int) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout Int, Int) -> Void", { $0 ^= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.bigEndian(Int)", "Int", "{ $0.bigEndian } as @Sendable (Int) -> Int", { $0.bigEndian } as @Sendable (Int) -> Int)
        добавить("Swift.Int.bitWidth()", "Int", "{ Int.bitWidth } as @Sendable () -> Int", { Int.bitWidth } as @Sendable () -> Int)
        добавить("Swift.Int.bitWidth(Int)", "Int", "{ $0.bitWidth } as @Sendable (Int) -> Int", { $0.bitWidth } as @Sendable (Int) -> Int)
        добавить("Swift.Int.byteSwapped(Int)", "Int", "{ $0.byteSwapped } as @Sendable (Int) -> Int", { $0.byteSwapped } as @Sendable (Int) -> Int)
    }

    private mutating func часть480() {
        добавить("Swift.Int.description(Int)", "String", "{ $0.description } as @Sendable (Int) -> String", { $0.description } as @Sendable (Int) -> String)
        добавить("Swift.Int.init()", "Int", "{ Int() } as @Sendable () -> Int", { Int() } as @Sendable () -> Int)
        добавить("Swift.Int.init(String)", "Int?", "{ Int($0) } as @Sendable (String) -> Int?", { Int($0) } as @Sendable (String) -> Int?)
        добавить("Swift.Int.init(bigEndian:Int)", "Int", "{ Int(bigEndian: $0) } as @Sendable (Int) -> Int", { Int(bigEndian: $0) } as @Sendable (Int) -> Int)
        добавить("Swift.Int.init(bitPattern:UInt)", "Int", "{ Int(bitPattern: $0) } as @Sendable (UInt) -> Int", { Int(bitPattern: $0) } as @Sendable (UInt) -> Int)
        добавить("Swift.Int.init(exactly:Double)", "Int?", "{ Int(exactly: $0) } as @Sendable (Double) -> Int?", { Int(exactly: $0) } as @Sendable (Double) -> Int?)
        добавить("Swift.Int.init(exactly:Float)", "Int?", "{ Int(exactly: $0) } as @Sendable (Float) -> Int?", { Int(exactly: $0) } as @Sendable (Float) -> Int?)
        #if arch(arm64)
        добавить("Swift.Int.init(exactly:Float16)", "Int?", "{ Int(exactly: $0) } as @Sendable (Float16) -> Int?", { Int(exactly: $0) } as @Sendable (Float16) -> Int?)
        #endif
        добавить("Swift.Int.init(integerLiteral:Int)", "Int", "{ Int(integerLiteral: $0) } as @Sendable (Int) -> Int", { Int(integerLiteral: $0) } as @Sendable (Int) -> Int)
        добавить("Swift.Int.init(littleEndian:Int)", "Int", "{ Int(littleEndian: $0) } as @Sendable (Int) -> Int", { Int(littleEndian: $0) } as @Sendable (Int) -> Int)
        добавить("Swift.Int.isMultiple(Int,Int)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (Int, Int) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (Int, Int) -> Bool)
        добавить("Swift.Int.isSigned()", "Bool", "{ Int.isSigned } as @Sendable () -> Bool", { Int.isSigned } as @Sendable () -> Bool)
        добавить("Swift.Int.leadingZeroBitCount(Int)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (Int) -> Int", { $0.leadingZeroBitCount } as @Sendable (Int) -> Int)
        добавить("Swift.Int.littleEndian(Int)", "Int", "{ $0.littleEndian } as @Sendable (Int) -> Int", { $0.littleEndian } as @Sendable (Int) -> Int)
        добавить("Swift.Int.magnitude(Int)", "UInt", "{ $0.magnitude } as @Sendable (Int) -> UInt", { $0.magnitude } as @Sendable (Int) -> UInt)
        добавить("Swift.Int.max()", "Int", "{ Int.max } as @Sendable () -> Int", { Int.max } as @Sendable () -> Int)
        добавить("Swift.Int.min()", "Int", "{ Int.min } as @Sendable () -> Int", { Int.min } as @Sendable () -> Int)
        добавить("Swift.Int.nonzeroBitCount(Int)", "Int", "{ $0.nonzeroBitCount } as @Sendable (Int) -> Int", { $0.nonzeroBitCount } as @Sendable (Int) -> Int)
        добавить("Swift.Int.signum(Int)", "Int", "{ $0.signum() } as @Sendable (Int) -> Int", { $0.signum() } as @Sendable (Int) -> Int)
        добавить("Swift.Int.trailingZeroBitCount(Int)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (Int) -> Int", { $0.trailingZeroBitCount } as @Sendable (Int) -> Int)
        добавить("Swift.Int.zero()", "Int", "{ Int.zero } as @Sendable () -> Int", { Int.zero } as @Sendable () -> Int)
        добавить("Swift.Int.|(Int,Int)", "Int", "{ $0 | $1 } as @Sendable (Int, Int) -> Int", { $0 | $1 } as @Sendable (Int, Int) -> Int)
        добавитьИзменение("Swift.Int.|=(Int,Int) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout Int, Int) -> Void", { $0 |= $1 } as @Sendable (inout Int, Int) -> Void)
        добавить("Swift.Int.~(Int)", "Int", "{ ~$0 } as @Sendable (Int) -> Int", { ~$0 } as @Sendable (Int) -> Int)
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.bigEndian(Int128)", "Int128", "{ $0.bigEndian } as @Sendable (Int128) -> Int128", { $0.bigEndian } as @Sendable (Int128) -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.bitWidth()", "Int", "{ Int128.bitWidth } as @Sendable () -> Int", { Int128.bitWidth } as @Sendable () -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.bitWidth(Int128)", "Int", "{ $0.bitWidth } as @Sendable (Int128) -> Int", { $0.bitWidth } as @Sendable (Int128) -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.byteSwapped(Int128)", "Int128", "{ $0.byteSwapped } as @Sendable (Int128) -> Int128", { $0.byteSwapped } as @Sendable (Int128) -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.description(Int128)", "String", "{ $0.description } as @Sendable (Int128) -> String", { $0.description } as @Sendable (Int128) -> String, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.init()", "Int128", "{ Int128() } as @Sendable () -> Int128", { Int128() } as @Sendable () -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.init(String)", "Int128?", "{ Int128($0) } as @Sendable (String) -> Int128?", { Int128($0) } as @Sendable (String) -> Int128?, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.init(bigEndian:Int128)", "Int128", "{ Int128(bigEndian: $0) } as @Sendable (Int128) -> Int128", { Int128(bigEndian: $0) } as @Sendable (Int128) -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.init(bitPattern:UInt128)", "Int128", "{ Int128(bitPattern: $0) } as @Sendable (UInt128) -> Int128", { Int128(bitPattern: $0) } as @Sendable (UInt128) -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.init(integerLiteral:Int128)", "Int128", "{ Int128(integerLiteral: $0) } as @Sendable (Int128) -> Int128", { Int128(integerLiteral: $0) } as @Sendable (Int128) -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.init(littleEndian:Int128)", "Int128", "{ Int128(littleEndian: $0) } as @Sendable (Int128) -> Int128", { Int128(littleEndian: $0) } as @Sendable (Int128) -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.isMultiple(Int128,Int128)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (Int128, Int128) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (Int128, Int128) -> Bool, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.isSigned()", "Bool", "{ Int128.isSigned } as @Sendable () -> Bool", { Int128.isSigned } as @Sendable () -> Bool, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.leadingZeroBitCount(Int128)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (Int128) -> Int", { $0.leadingZeroBitCount } as @Sendable (Int128) -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.littleEndian(Int128)", "Int128", "{ $0.littleEndian } as @Sendable (Int128) -> Int128", { $0.littleEndian } as @Sendable (Int128) -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.max()", "Int128", "{ Int128.max } as @Sendable () -> Int128", { Int128.max } as @Sendable () -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.min()", "Int128", "{ Int128.min } as @Sendable () -> Int128", { Int128.min } as @Sendable () -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.nonzeroBitCount(Int128)", "Int", "{ $0.nonzeroBitCount } as @Sendable (Int128) -> Int", { $0.nonzeroBitCount } as @Sendable (Int128) -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.signum(Int128)", "Int128", "{ $0.signum() } as @Sendable (Int128) -> Int128", { $0.signum() } as @Sendable (Int128) -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.trailingZeroBitCount(Int128)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (Int128) -> Int", { $0.trailingZeroBitCount } as @Sendable (Int128) -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.Int128.zero()", "Int128", "{ Int128.zero } as @Sendable () -> Int128", { Int128.zero } as @Sendable () -> Int128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        добавить("Swift.Int16.!=(Int16,Int16)", "Bool", "{ $0 != $1 } as @Sendable (Int16, Int16) -> Bool", { $0 != $1 } as @Sendable (Int16, Int16) -> Bool)
        добавить("Swift.Int16.%(Int16,Int16)", "Int16", "{ $0 % $1 } as @Sendable (Int16, Int16) -> Int16", { $0 % $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.%=(Int16,Int16) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 %= $1 } as @Sendable (inout Int16, Int16) -> Void)
    }

    private mutating func часть528() {
        добавить("Swift.Int16.&(Int16,Int16)", "Int16", "{ $0 & $1 } as @Sendable (Int16, Int16) -> Int16", { $0 & $1 } as @Sendable (Int16, Int16) -> Int16)
        добавить("Swift.Int16.&*(Int16,Int16)", "Int16", "{ $0 &* $1 } as @Sendable (Int16, Int16) -> Int16", { $0 &* $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.&*=(Int16,Int16) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 &*= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.&+(Int16,Int16)", "Int16", "{ $0 &+ $1 } as @Sendable (Int16, Int16) -> Int16", { $0 &+ $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.&+=(Int16,Int16) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 &+= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.&-(Int16,Int16)", "Int16", "{ $0 &- $1 } as @Sendable (Int16, Int16) -> Int16", { $0 &- $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.&-=(Int16,Int16) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 &-= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.&<<(Int16,Int16)", "Int16", "{ $0 &<< $1 } as @Sendable (Int16, Int16) -> Int16", { $0 &<< $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.&<<=(Int16,Int16) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 &<<= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавитьИзменение("Swift.Int16.&=(Int16,Int16) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 &= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.&>>(Int16,Int16)", "Int16", "{ $0 &>> $1 } as @Sendable (Int16, Int16) -> Int16", { $0 &>> $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.&>>=(Int16,Int16) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 &>>= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.*(Int16,Int16)", "Int16", "{ $0 * $1 } as @Sendable (Int16, Int16) -> Int16", { $0 * $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.*=(Int16,Int16) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 *= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.+(Int16)", "Int16", "{ +$0 } as @Sendable (Int16) -> Int16", { +$0 } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.+(Int16,Int16)", "Int16", "{ $0 + $1 } as @Sendable (Int16, Int16) -> Int16", { $0 + $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.+=(Int16,Int16) mutating", "Void", "{ $0 += $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 += $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.-(Int16)", "Int16", "{ -$0 } as @Sendable (Int16) -> Int16", { -$0 } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.-(Int16,Int16)", "Int16", "{ $0 - $1 } as @Sendable (Int16, Int16) -> Int16", { $0 - $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.-=(Int16,Int16) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 -= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16./(Int16,Int16)", "Int16", "{ $0 / $1 } as @Sendable (Int16, Int16) -> Int16", { $0 / $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16./=(Int16,Int16) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 /= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.<(Int16,Int16)", "Bool", "{ $0 < $1 } as @Sendable (Int16, Int16) -> Bool", { $0 < $1 } as @Sendable (Int16, Int16) -> Bool)
        добавить("Swift.Int16.<=(Int16,Int16)", "Bool", "{ $0 <= $1 } as @Sendable (Int16, Int16) -> Bool", { $0 <= $1 } as @Sendable (Int16, Int16) -> Bool)
        добавить("Swift.Int16.==(Int16,Int16)", "Bool", "{ $0 == $1 } as @Sendable (Int16, Int16) -> Bool", { $0 == $1 } as @Sendable (Int16, Int16) -> Bool)
        добавить("Swift.Int16.>(Int16,Int16)", "Bool", "{ $0 > $1 } as @Sendable (Int16, Int16) -> Bool", { $0 > $1 } as @Sendable (Int16, Int16) -> Bool)
        добавить("Swift.Int16.>=(Int16,Int16)", "Bool", "{ $0 >= $1 } as @Sendable (Int16, Int16) -> Bool", { $0 >= $1 } as @Sendable (Int16, Int16) -> Bool)
        добавить("Swift.Int16.^(Int16,Int16)", "Int16", "{ $0 ^ $1 } as @Sendable (Int16, Int16) -> Int16", { $0 ^ $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.^=(Int16,Int16) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 ^= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.bigEndian(Int16)", "Int16", "{ $0.bigEndian } as @Sendable (Int16) -> Int16", { $0.bigEndian } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.bitWidth()", "Int", "{ Int16.bitWidth } as @Sendable () -> Int", { Int16.bitWidth } as @Sendable () -> Int)
        добавить("Swift.Int16.bitWidth(Int16)", "Int", "{ $0.bitWidth } as @Sendable (Int16) -> Int", { $0.bitWidth } as @Sendable (Int16) -> Int)
        добавить("Swift.Int16.byteSwapped(Int16)", "Int16", "{ $0.byteSwapped } as @Sendable (Int16) -> Int16", { $0.byteSwapped } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.description(Int16)", "String", "{ $0.description } as @Sendable (Int16) -> String", { $0.description } as @Sendable (Int16) -> String)
        добавить("Swift.Int16.init()", "Int16", "{ Int16() } as @Sendable () -> Int16", { Int16() } as @Sendable () -> Int16)
        добавить("Swift.Int16.init(String)", "Int16?", "{ Int16($0) } as @Sendable (String) -> Int16?", { Int16($0) } as @Sendable (String) -> Int16?)
        добавить("Swift.Int16.init(bigEndian:Int16)", "Int16", "{ Int16(bigEndian: $0) } as @Sendable (Int16) -> Int16", { Int16(bigEndian: $0) } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.init(bitPattern:UInt16)", "Int16", "{ Int16(bitPattern: $0) } as @Sendable (UInt16) -> Int16", { Int16(bitPattern: $0) } as @Sendable (UInt16) -> Int16)
        добавить("Swift.Int16.init(exactly:Double)", "Int16?", "{ Int16(exactly: $0) } as @Sendable (Double) -> Int16?", { Int16(exactly: $0) } as @Sendable (Double) -> Int16?)
        добавить("Swift.Int16.init(exactly:Float)", "Int16?", "{ Int16(exactly: $0) } as @Sendable (Float) -> Int16?", { Int16(exactly: $0) } as @Sendable (Float) -> Int16?)
        #if arch(arm64)
        добавить("Swift.Int16.init(exactly:Float16)", "Int16?", "{ Int16(exactly: $0) } as @Sendable (Float16) -> Int16?", { Int16(exactly: $0) } as @Sendable (Float16) -> Int16?)
        #endif
        добавить("Swift.Int16.init(integerLiteral:Int16)", "Int16", "{ Int16(integerLiteral: $0) } as @Sendable (Int16) -> Int16", { Int16(integerLiteral: $0) } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.init(littleEndian:Int16)", "Int16", "{ Int16(littleEndian: $0) } as @Sendable (Int16) -> Int16", { Int16(littleEndian: $0) } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.isMultiple(Int16,Int16)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (Int16, Int16) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (Int16, Int16) -> Bool)
        добавить("Swift.Int16.isSigned()", "Bool", "{ Int16.isSigned } as @Sendable () -> Bool", { Int16.isSigned } as @Sendable () -> Bool)
        добавить("Swift.Int16.leadingZeroBitCount(Int16)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (Int16) -> Int", { $0.leadingZeroBitCount } as @Sendable (Int16) -> Int)
        добавить("Swift.Int16.littleEndian(Int16)", "Int16", "{ $0.littleEndian } as @Sendable (Int16) -> Int16", { $0.littleEndian } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.magnitude(Int16)", "UInt16", "{ $0.magnitude } as @Sendable (Int16) -> UInt16", { $0.magnitude } as @Sendable (Int16) -> UInt16)
    }

    private mutating func часть576() {
        добавить("Swift.Int16.max()", "Int16", "{ Int16.max } as @Sendable () -> Int16", { Int16.max } as @Sendable () -> Int16)
        добавить("Swift.Int16.min()", "Int16", "{ Int16.min } as @Sendable () -> Int16", { Int16.min } as @Sendable () -> Int16)
        добавить("Swift.Int16.nonzeroBitCount(Int16)", "Int", "{ $0.nonzeroBitCount } as @Sendable (Int16) -> Int", { $0.nonzeroBitCount } as @Sendable (Int16) -> Int)
        добавить("Swift.Int16.signum(Int16)", "Int16", "{ $0.signum() } as @Sendable (Int16) -> Int16", { $0.signum() } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int16.trailingZeroBitCount(Int16)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (Int16) -> Int", { $0.trailingZeroBitCount } as @Sendable (Int16) -> Int)
        добавить("Swift.Int16.zero()", "Int16", "{ Int16.zero } as @Sendable () -> Int16", { Int16.zero } as @Sendable () -> Int16)
        добавить("Swift.Int16.|(Int16,Int16)", "Int16", "{ $0 | $1 } as @Sendable (Int16, Int16) -> Int16", { $0 | $1 } as @Sendable (Int16, Int16) -> Int16)
        добавитьИзменение("Swift.Int16.|=(Int16,Int16) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout Int16, Int16) -> Void", { $0 |= $1 } as @Sendable (inout Int16, Int16) -> Void)
        добавить("Swift.Int16.~(Int16)", "Int16", "{ ~$0 } as @Sendable (Int16) -> Int16", { ~$0 } as @Sendable (Int16) -> Int16)
        добавить("Swift.Int32.!=(Int32,Int32)", "Bool", "{ $0 != $1 } as @Sendable (Int32, Int32) -> Bool", { $0 != $1 } as @Sendable (Int32, Int32) -> Bool)
        добавить("Swift.Int32.%(Int32,Int32)", "Int32", "{ $0 % $1 } as @Sendable (Int32, Int32) -> Int32", { $0 % $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.%=(Int32,Int32) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 %= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.&(Int32,Int32)", "Int32", "{ $0 & $1 } as @Sendable (Int32, Int32) -> Int32", { $0 & $1 } as @Sendable (Int32, Int32) -> Int32)
        добавить("Swift.Int32.&*(Int32,Int32)", "Int32", "{ $0 &* $1 } as @Sendable (Int32, Int32) -> Int32", { $0 &* $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.&*=(Int32,Int32) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 &*= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.&+(Int32,Int32)", "Int32", "{ $0 &+ $1 } as @Sendable (Int32, Int32) -> Int32", { $0 &+ $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.&+=(Int32,Int32) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 &+= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.&-(Int32,Int32)", "Int32", "{ $0 &- $1 } as @Sendable (Int32, Int32) -> Int32", { $0 &- $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.&-=(Int32,Int32) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 &-= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.&<<(Int32,Int32)", "Int32", "{ $0 &<< $1 } as @Sendable (Int32, Int32) -> Int32", { $0 &<< $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.&<<=(Int32,Int32) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 &<<= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавитьИзменение("Swift.Int32.&=(Int32,Int32) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 &= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.&>>(Int32,Int32)", "Int32", "{ $0 &>> $1 } as @Sendable (Int32, Int32) -> Int32", { $0 &>> $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.&>>=(Int32,Int32) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 &>>= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.*(Int32,Int32)", "Int32", "{ $0 * $1 } as @Sendable (Int32, Int32) -> Int32", { $0 * $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.*=(Int32,Int32) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 *= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.+(Int32)", "Int32", "{ +$0 } as @Sendable (Int32) -> Int32", { +$0 } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.+(Int32,Int32)", "Int32", "{ $0 + $1 } as @Sendable (Int32, Int32) -> Int32", { $0 + $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.+=(Int32,Int32) mutating", "Void", "{ $0 += $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 += $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.-(Int32)", "Int32", "{ -$0 } as @Sendable (Int32) -> Int32", { -$0 } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.-(Int32,Int32)", "Int32", "{ $0 - $1 } as @Sendable (Int32, Int32) -> Int32", { $0 - $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.-=(Int32,Int32) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 -= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32./(Int32,Int32)", "Int32", "{ $0 / $1 } as @Sendable (Int32, Int32) -> Int32", { $0 / $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32./=(Int32,Int32) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 /= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.<(Int32,Int32)", "Bool", "{ $0 < $1 } as @Sendable (Int32, Int32) -> Bool", { $0 < $1 } as @Sendable (Int32, Int32) -> Bool)
        добавить("Swift.Int32.<=(Int32,Int32)", "Bool", "{ $0 <= $1 } as @Sendable (Int32, Int32) -> Bool", { $0 <= $1 } as @Sendable (Int32, Int32) -> Bool)
        добавить("Swift.Int32.==(Int32,Int32)", "Bool", "{ $0 == $1 } as @Sendable (Int32, Int32) -> Bool", { $0 == $1 } as @Sendable (Int32, Int32) -> Bool)
        добавить("Swift.Int32.>(Int32,Int32)", "Bool", "{ $0 > $1 } as @Sendable (Int32, Int32) -> Bool", { $0 > $1 } as @Sendable (Int32, Int32) -> Bool)
        добавить("Swift.Int32.>=(Int32,Int32)", "Bool", "{ $0 >= $1 } as @Sendable (Int32, Int32) -> Bool", { $0 >= $1 } as @Sendable (Int32, Int32) -> Bool)
        добавить("Swift.Int32.^(Int32,Int32)", "Int32", "{ $0 ^ $1 } as @Sendable (Int32, Int32) -> Int32", { $0 ^ $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.^=(Int32,Int32) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 ^= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.bigEndian(Int32)", "Int32", "{ $0.bigEndian } as @Sendable (Int32) -> Int32", { $0.bigEndian } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.bitWidth()", "Int", "{ Int32.bitWidth } as @Sendable () -> Int", { Int32.bitWidth } as @Sendable () -> Int)
        добавить("Swift.Int32.bitWidth(Int32)", "Int", "{ $0.bitWidth } as @Sendable (Int32) -> Int", { $0.bitWidth } as @Sendable (Int32) -> Int)
        добавить("Swift.Int32.byteSwapped(Int32)", "Int32", "{ $0.byteSwapped } as @Sendable (Int32) -> Int32", { $0.byteSwapped } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.description(Int32)", "String", "{ $0.description } as @Sendable (Int32) -> String", { $0.description } as @Sendable (Int32) -> String)
        добавить("Swift.Int32.init()", "Int32", "{ Int32() } as @Sendable () -> Int32", { Int32() } as @Sendable () -> Int32)
        добавить("Swift.Int32.init(String)", "Int32?", "{ Int32($0) } as @Sendable (String) -> Int32?", { Int32($0) } as @Sendable (String) -> Int32?)
    }

    private mutating func часть624() {
        добавить("Swift.Int32.init(bigEndian:Int32)", "Int32", "{ Int32(bigEndian: $0) } as @Sendable (Int32) -> Int32", { Int32(bigEndian: $0) } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.init(bitPattern:UInt32)", "Int32", "{ Int32(bitPattern: $0) } as @Sendable (UInt32) -> Int32", { Int32(bitPattern: $0) } as @Sendable (UInt32) -> Int32)
        добавить("Swift.Int32.init(exactly:Double)", "Int32?", "{ Int32(exactly: $0) } as @Sendable (Double) -> Int32?", { Int32(exactly: $0) } as @Sendable (Double) -> Int32?)
        добавить("Swift.Int32.init(exactly:Float)", "Int32?", "{ Int32(exactly: $0) } as @Sendable (Float) -> Int32?", { Int32(exactly: $0) } as @Sendable (Float) -> Int32?)
        #if arch(arm64)
        добавить("Swift.Int32.init(exactly:Float16)", "Int32?", "{ Int32(exactly: $0) } as @Sendable (Float16) -> Int32?", { Int32(exactly: $0) } as @Sendable (Float16) -> Int32?)
        #endif
        добавить("Swift.Int32.init(integerLiteral:Int32)", "Int32", "{ Int32(integerLiteral: $0) } as @Sendable (Int32) -> Int32", { Int32(integerLiteral: $0) } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.init(littleEndian:Int32)", "Int32", "{ Int32(littleEndian: $0) } as @Sendable (Int32) -> Int32", { Int32(littleEndian: $0) } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.isMultiple(Int32,Int32)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (Int32, Int32) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (Int32, Int32) -> Bool)
        добавить("Swift.Int32.isSigned()", "Bool", "{ Int32.isSigned } as @Sendable () -> Bool", { Int32.isSigned } as @Sendable () -> Bool)
        добавить("Swift.Int32.leadingZeroBitCount(Int32)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (Int32) -> Int", { $0.leadingZeroBitCount } as @Sendable (Int32) -> Int)
        добавить("Swift.Int32.littleEndian(Int32)", "Int32", "{ $0.littleEndian } as @Sendable (Int32) -> Int32", { $0.littleEndian } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.magnitude(Int32)", "UInt32", "{ $0.magnitude } as @Sendable (Int32) -> UInt32", { $0.magnitude } as @Sendable (Int32) -> UInt32)
        добавить("Swift.Int32.max()", "Int32", "{ Int32.max } as @Sendable () -> Int32", { Int32.max } as @Sendable () -> Int32)
        добавить("Swift.Int32.min()", "Int32", "{ Int32.min } as @Sendable () -> Int32", { Int32.min } as @Sendable () -> Int32)
        добавить("Swift.Int32.nonzeroBitCount(Int32)", "Int", "{ $0.nonzeroBitCount } as @Sendable (Int32) -> Int", { $0.nonzeroBitCount } as @Sendable (Int32) -> Int)
        добавить("Swift.Int32.signum(Int32)", "Int32", "{ $0.signum() } as @Sendable (Int32) -> Int32", { $0.signum() } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int32.trailingZeroBitCount(Int32)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (Int32) -> Int", { $0.trailingZeroBitCount } as @Sendable (Int32) -> Int)
        добавить("Swift.Int32.zero()", "Int32", "{ Int32.zero } as @Sendable () -> Int32", { Int32.zero } as @Sendable () -> Int32)
        добавить("Swift.Int32.|(Int32,Int32)", "Int32", "{ $0 | $1 } as @Sendable (Int32, Int32) -> Int32", { $0 | $1 } as @Sendable (Int32, Int32) -> Int32)
        добавитьИзменение("Swift.Int32.|=(Int32,Int32) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout Int32, Int32) -> Void", { $0 |= $1 } as @Sendable (inout Int32, Int32) -> Void)
        добавить("Swift.Int32.~(Int32)", "Int32", "{ ~$0 } as @Sendable (Int32) -> Int32", { ~$0 } as @Sendable (Int32) -> Int32)
        добавить("Swift.Int64.!=(Int64,Int64)", "Bool", "{ $0 != $1 } as @Sendable (Int64, Int64) -> Bool", { $0 != $1 } as @Sendable (Int64, Int64) -> Bool)
        добавить("Swift.Int64.%(Int64,Int64)", "Int64", "{ $0 % $1 } as @Sendable (Int64, Int64) -> Int64", { $0 % $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.%=(Int64,Int64) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 %= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.&(Int64,Int64)", "Int64", "{ $0 & $1 } as @Sendable (Int64, Int64) -> Int64", { $0 & $1 } as @Sendable (Int64, Int64) -> Int64)
        добавить("Swift.Int64.&*(Int64,Int64)", "Int64", "{ $0 &* $1 } as @Sendable (Int64, Int64) -> Int64", { $0 &* $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.&*=(Int64,Int64) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 &*= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.&+(Int64,Int64)", "Int64", "{ $0 &+ $1 } as @Sendable (Int64, Int64) -> Int64", { $0 &+ $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.&+=(Int64,Int64) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 &+= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.&-(Int64,Int64)", "Int64", "{ $0 &- $1 } as @Sendable (Int64, Int64) -> Int64", { $0 &- $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.&-=(Int64,Int64) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 &-= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.&<<(Int64,Int64)", "Int64", "{ $0 &<< $1 } as @Sendable (Int64, Int64) -> Int64", { $0 &<< $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.&<<=(Int64,Int64) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 &<<= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавитьИзменение("Swift.Int64.&=(Int64,Int64) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 &= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.&>>(Int64,Int64)", "Int64", "{ $0 &>> $1 } as @Sendable (Int64, Int64) -> Int64", { $0 &>> $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.&>>=(Int64,Int64) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 &>>= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.*(Int64,Int64)", "Int64", "{ $0 * $1 } as @Sendable (Int64, Int64) -> Int64", { $0 * $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.*=(Int64,Int64) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 *= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.+(Int64)", "Int64", "{ +$0 } as @Sendable (Int64) -> Int64", { +$0 } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.+(Int64,Int64)", "Int64", "{ $0 + $1 } as @Sendable (Int64, Int64) -> Int64", { $0 + $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.+=(Int64,Int64) mutating", "Void", "{ $0 += $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 += $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.-(Int64)", "Int64", "{ -$0 } as @Sendable (Int64) -> Int64", { -$0 } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.-(Int64,Int64)", "Int64", "{ $0 - $1 } as @Sendable (Int64, Int64) -> Int64", { $0 - $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.-=(Int64,Int64) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 -= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64./(Int64,Int64)", "Int64", "{ $0 / $1 } as @Sendable (Int64, Int64) -> Int64", { $0 / $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64./=(Int64,Int64) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 /= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.<(Int64,Int64)", "Bool", "{ $0 < $1 } as @Sendable (Int64, Int64) -> Bool", { $0 < $1 } as @Sendable (Int64, Int64) -> Bool)
        добавить("Swift.Int64.<=(Int64,Int64)", "Bool", "{ $0 <= $1 } as @Sendable (Int64, Int64) -> Bool", { $0 <= $1 } as @Sendable (Int64, Int64) -> Bool)
    }

    private mutating func часть672() {
        добавить("Swift.Int64.==(Int64,Int64)", "Bool", "{ $0 == $1 } as @Sendable (Int64, Int64) -> Bool", { $0 == $1 } as @Sendable (Int64, Int64) -> Bool)
        добавить("Swift.Int64.>(Int64,Int64)", "Bool", "{ $0 > $1 } as @Sendable (Int64, Int64) -> Bool", { $0 > $1 } as @Sendable (Int64, Int64) -> Bool)
        добавить("Swift.Int64.>=(Int64,Int64)", "Bool", "{ $0 >= $1 } as @Sendable (Int64, Int64) -> Bool", { $0 >= $1 } as @Sendable (Int64, Int64) -> Bool)
        добавить("Swift.Int64.^(Int64,Int64)", "Int64", "{ $0 ^ $1 } as @Sendable (Int64, Int64) -> Int64", { $0 ^ $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.^=(Int64,Int64) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 ^= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.bigEndian(Int64)", "Int64", "{ $0.bigEndian } as @Sendable (Int64) -> Int64", { $0.bigEndian } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.bitWidth()", "Int", "{ Int64.bitWidth } as @Sendable () -> Int", { Int64.bitWidth } as @Sendable () -> Int)
        добавить("Swift.Int64.bitWidth(Int64)", "Int", "{ $0.bitWidth } as @Sendable (Int64) -> Int", { $0.bitWidth } as @Sendable (Int64) -> Int)
        добавить("Swift.Int64.byteSwapped(Int64)", "Int64", "{ $0.byteSwapped } as @Sendable (Int64) -> Int64", { $0.byteSwapped } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.description(Int64)", "String", "{ $0.description } as @Sendable (Int64) -> String", { $0.description } as @Sendable (Int64) -> String)
        добавить("Swift.Int64.init()", "Int64", "{ Int64() } as @Sendable () -> Int64", { Int64() } as @Sendable () -> Int64)
        добавить("Swift.Int64.init(String)", "Int64?", "{ Int64($0) } as @Sendable (String) -> Int64?", { Int64($0) } as @Sendable (String) -> Int64?)
        добавить("Swift.Int64.init(bigEndian:Int64)", "Int64", "{ Int64(bigEndian: $0) } as @Sendable (Int64) -> Int64", { Int64(bigEndian: $0) } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.init(bitPattern:UInt64)", "Int64", "{ Int64(bitPattern: $0) } as @Sendable (UInt64) -> Int64", { Int64(bitPattern: $0) } as @Sendable (UInt64) -> Int64)
        добавить("Swift.Int64.init(exactly:Double)", "Int64?", "{ Int64(exactly: $0) } as @Sendable (Double) -> Int64?", { Int64(exactly: $0) } as @Sendable (Double) -> Int64?)
        добавить("Swift.Int64.init(exactly:Float)", "Int64?", "{ Int64(exactly: $0) } as @Sendable (Float) -> Int64?", { Int64(exactly: $0) } as @Sendable (Float) -> Int64?)
        #if arch(arm64)
        добавить("Swift.Int64.init(exactly:Float16)", "Int64?", "{ Int64(exactly: $0) } as @Sendable (Float16) -> Int64?", { Int64(exactly: $0) } as @Sendable (Float16) -> Int64?)
        #endif
        добавить("Swift.Int64.init(integerLiteral:Int64)", "Int64", "{ Int64(integerLiteral: $0) } as @Sendable (Int64) -> Int64", { Int64(integerLiteral: $0) } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.init(littleEndian:Int64)", "Int64", "{ Int64(littleEndian: $0) } as @Sendable (Int64) -> Int64", { Int64(littleEndian: $0) } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.isMultiple(Int64,Int64)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (Int64, Int64) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (Int64, Int64) -> Bool)
        добавить("Swift.Int64.isSigned()", "Bool", "{ Int64.isSigned } as @Sendable () -> Bool", { Int64.isSigned } as @Sendable () -> Bool)
        добавить("Swift.Int64.leadingZeroBitCount(Int64)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (Int64) -> Int", { $0.leadingZeroBitCount } as @Sendable (Int64) -> Int)
        добавить("Swift.Int64.littleEndian(Int64)", "Int64", "{ $0.littleEndian } as @Sendable (Int64) -> Int64", { $0.littleEndian } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.magnitude(Int64)", "UInt64", "{ $0.magnitude } as @Sendable (Int64) -> UInt64", { $0.magnitude } as @Sendable (Int64) -> UInt64)
        добавить("Swift.Int64.max()", "Int64", "{ Int64.max } as @Sendable () -> Int64", { Int64.max } as @Sendable () -> Int64)
        добавить("Swift.Int64.min()", "Int64", "{ Int64.min } as @Sendable () -> Int64", { Int64.min } as @Sendable () -> Int64)
        добавить("Swift.Int64.nonzeroBitCount(Int64)", "Int", "{ $0.nonzeroBitCount } as @Sendable (Int64) -> Int", { $0.nonzeroBitCount } as @Sendable (Int64) -> Int)
        добавить("Swift.Int64.signum(Int64)", "Int64", "{ $0.signum() } as @Sendable (Int64) -> Int64", { $0.signum() } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int64.trailingZeroBitCount(Int64)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (Int64) -> Int", { $0.trailingZeroBitCount } as @Sendable (Int64) -> Int)
        добавить("Swift.Int64.zero()", "Int64", "{ Int64.zero } as @Sendable () -> Int64", { Int64.zero } as @Sendable () -> Int64)
        добавить("Swift.Int64.|(Int64,Int64)", "Int64", "{ $0 | $1 } as @Sendable (Int64, Int64) -> Int64", { $0 | $1 } as @Sendable (Int64, Int64) -> Int64)
        добавитьИзменение("Swift.Int64.|=(Int64,Int64) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout Int64, Int64) -> Void", { $0 |= $1 } as @Sendable (inout Int64, Int64) -> Void)
        добавить("Swift.Int64.~(Int64)", "Int64", "{ ~$0 } as @Sendable (Int64) -> Int64", { ~$0 } as @Sendable (Int64) -> Int64)
        добавить("Swift.Int8.!=(Int8,Int8)", "Bool", "{ $0 != $1 } as @Sendable (Int8, Int8) -> Bool", { $0 != $1 } as @Sendable (Int8, Int8) -> Bool)
        добавить("Swift.Int8.%(Int8,Int8)", "Int8", "{ $0 % $1 } as @Sendable (Int8, Int8) -> Int8", { $0 % $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.%=(Int8,Int8) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 %= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.&(Int8,Int8)", "Int8", "{ $0 & $1 } as @Sendable (Int8, Int8) -> Int8", { $0 & $1 } as @Sendable (Int8, Int8) -> Int8)
        добавить("Swift.Int8.&*(Int8,Int8)", "Int8", "{ $0 &* $1 } as @Sendable (Int8, Int8) -> Int8", { $0 &* $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.&*=(Int8,Int8) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 &*= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.&+(Int8,Int8)", "Int8", "{ $0 &+ $1 } as @Sendable (Int8, Int8) -> Int8", { $0 &+ $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.&+=(Int8,Int8) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 &+= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.&-(Int8,Int8)", "Int8", "{ $0 &- $1 } as @Sendable (Int8, Int8) -> Int8", { $0 &- $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.&-=(Int8,Int8) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 &-= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.&<<(Int8,Int8)", "Int8", "{ $0 &<< $1 } as @Sendable (Int8, Int8) -> Int8", { $0 &<< $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.&<<=(Int8,Int8) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 &<<= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавитьИзменение("Swift.Int8.&=(Int8,Int8) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 &= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.&>>(Int8,Int8)", "Int8", "{ $0 &>> $1 } as @Sendable (Int8, Int8) -> Int8", { $0 &>> $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.&>>=(Int8,Int8) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 &>>= $1 } as @Sendable (inout Int8, Int8) -> Void)
    }

    private mutating func часть720() {
        добавить("Swift.Int8.*(Int8,Int8)", "Int8", "{ $0 * $1 } as @Sendable (Int8, Int8) -> Int8", { $0 * $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.*=(Int8,Int8) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 *= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.+(Int8)", "Int8", "{ +$0 } as @Sendable (Int8) -> Int8", { +$0 } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.+(Int8,Int8)", "Int8", "{ $0 + $1 } as @Sendable (Int8, Int8) -> Int8", { $0 + $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.+=(Int8,Int8) mutating", "Void", "{ $0 += $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 += $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.-(Int8)", "Int8", "{ -$0 } as @Sendable (Int8) -> Int8", { -$0 } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.-(Int8,Int8)", "Int8", "{ $0 - $1 } as @Sendable (Int8, Int8) -> Int8", { $0 - $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.-=(Int8,Int8) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 -= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8./(Int8,Int8)", "Int8", "{ $0 / $1 } as @Sendable (Int8, Int8) -> Int8", { $0 / $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8./=(Int8,Int8) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 /= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.<(Int8,Int8)", "Bool", "{ $0 < $1 } as @Sendable (Int8, Int8) -> Bool", { $0 < $1 } as @Sendable (Int8, Int8) -> Bool)
        добавить("Swift.Int8.<=(Int8,Int8)", "Bool", "{ $0 <= $1 } as @Sendable (Int8, Int8) -> Bool", { $0 <= $1 } as @Sendable (Int8, Int8) -> Bool)
        добавить("Swift.Int8.==(Int8,Int8)", "Bool", "{ $0 == $1 } as @Sendable (Int8, Int8) -> Bool", { $0 == $1 } as @Sendable (Int8, Int8) -> Bool)
        добавить("Swift.Int8.>(Int8,Int8)", "Bool", "{ $0 > $1 } as @Sendable (Int8, Int8) -> Bool", { $0 > $1 } as @Sendable (Int8, Int8) -> Bool)
        добавить("Swift.Int8.>=(Int8,Int8)", "Bool", "{ $0 >= $1 } as @Sendable (Int8, Int8) -> Bool", { $0 >= $1 } as @Sendable (Int8, Int8) -> Bool)
        добавить("Swift.Int8.^(Int8,Int8)", "Int8", "{ $0 ^ $1 } as @Sendable (Int8, Int8) -> Int8", { $0 ^ $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.^=(Int8,Int8) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 ^= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.bigEndian(Int8)", "Int8", "{ $0.bigEndian } as @Sendable (Int8) -> Int8", { $0.bigEndian } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.bitWidth()", "Int", "{ Int8.bitWidth } as @Sendable () -> Int", { Int8.bitWidth } as @Sendable () -> Int)
        добавить("Swift.Int8.bitWidth(Int8)", "Int", "{ $0.bitWidth } as @Sendable (Int8) -> Int", { $0.bitWidth } as @Sendable (Int8) -> Int)
        добавить("Swift.Int8.byteSwapped(Int8)", "Int8", "{ $0.byteSwapped } as @Sendable (Int8) -> Int8", { $0.byteSwapped } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.description(Int8)", "String", "{ $0.description } as @Sendable (Int8) -> String", { $0.description } as @Sendable (Int8) -> String)
        добавить("Swift.Int8.init()", "Int8", "{ Int8() } as @Sendable () -> Int8", { Int8() } as @Sendable () -> Int8)
        добавить("Swift.Int8.init(String)", "Int8?", "{ Int8($0) } as @Sendable (String) -> Int8?", { Int8($0) } as @Sendable (String) -> Int8?)
        добавить("Swift.Int8.init(bigEndian:Int8)", "Int8", "{ Int8(bigEndian: $0) } as @Sendable (Int8) -> Int8", { Int8(bigEndian: $0) } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.init(bitPattern:UInt8)", "Int8", "{ Int8(bitPattern: $0) } as @Sendable (UInt8) -> Int8", { Int8(bitPattern: $0) } as @Sendable (UInt8) -> Int8)
        добавить("Swift.Int8.init(exactly:Double)", "Int8?", "{ Int8(exactly: $0) } as @Sendable (Double) -> Int8?", { Int8(exactly: $0) } as @Sendable (Double) -> Int8?)
        добавить("Swift.Int8.init(exactly:Float)", "Int8?", "{ Int8(exactly: $0) } as @Sendable (Float) -> Int8?", { Int8(exactly: $0) } as @Sendable (Float) -> Int8?)
        #if arch(arm64)
        добавить("Swift.Int8.init(exactly:Float16)", "Int8?", "{ Int8(exactly: $0) } as @Sendable (Float16) -> Int8?", { Int8(exactly: $0) } as @Sendable (Float16) -> Int8?)
        #endif
        добавить("Swift.Int8.init(integerLiteral:Int8)", "Int8", "{ Int8(integerLiteral: $0) } as @Sendable (Int8) -> Int8", { Int8(integerLiteral: $0) } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.init(littleEndian:Int8)", "Int8", "{ Int8(littleEndian: $0) } as @Sendable (Int8) -> Int8", { Int8(littleEndian: $0) } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.isMultiple(Int8,Int8)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (Int8, Int8) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (Int8, Int8) -> Bool)
        добавить("Swift.Int8.isSigned()", "Bool", "{ Int8.isSigned } as @Sendable () -> Bool", { Int8.isSigned } as @Sendable () -> Bool)
        добавить("Swift.Int8.leadingZeroBitCount(Int8)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (Int8) -> Int", { $0.leadingZeroBitCount } as @Sendable (Int8) -> Int)
        добавить("Swift.Int8.littleEndian(Int8)", "Int8", "{ $0.littleEndian } as @Sendable (Int8) -> Int8", { $0.littleEndian } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.magnitude(Int8)", "UInt8", "{ $0.magnitude } as @Sendable (Int8) -> UInt8", { $0.magnitude } as @Sendable (Int8) -> UInt8)
        добавить("Swift.Int8.max()", "Int8", "{ Int8.max } as @Sendable () -> Int8", { Int8.max } as @Sendable () -> Int8)
        добавить("Swift.Int8.min()", "Int8", "{ Int8.min } as @Sendable () -> Int8", { Int8.min } as @Sendable () -> Int8)
        добавить("Swift.Int8.nonzeroBitCount(Int8)", "Int", "{ $0.nonzeroBitCount } as @Sendable (Int8) -> Int", { $0.nonzeroBitCount } as @Sendable (Int8) -> Int)
        добавить("Swift.Int8.signum(Int8)", "Int8", "{ $0.signum() } as @Sendable (Int8) -> Int8", { $0.signum() } as @Sendable (Int8) -> Int8)
        добавить("Swift.Int8.trailingZeroBitCount(Int8)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (Int8) -> Int", { $0.trailingZeroBitCount } as @Sendable (Int8) -> Int)
        добавить("Swift.Int8.zero()", "Int8", "{ Int8.zero } as @Sendable () -> Int8", { Int8.zero } as @Sendable () -> Int8)
        добавить("Swift.Int8.|(Int8,Int8)", "Int8", "{ $0 | $1 } as @Sendable (Int8, Int8) -> Int8", { $0 | $1 } as @Sendable (Int8, Int8) -> Int8)
        добавитьИзменение("Swift.Int8.|=(Int8,Int8) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout Int8, Int8) -> Void", { $0 |= $1 } as @Sendable (inout Int8, Int8) -> Void)
        добавить("Swift.Int8.~(Int8)", "Int8", "{ ~$0 } as @Sendable (Int8) -> Int8", { ~$0 } as @Sendable (Int8) -> Int8)
        добавить("Swift.Optional<Int?>.debugDescription(Optional<Int?>)", "String", "{ $0.debugDescription } as @Sendable (Optional<Int?>) -> String", { $0.debugDescription } as @Sendable (Optional<Int?>) -> String)
        добавить("Swift.Optional<Int?>.none()", "Optional<Int?>", "{ Optional<Int?>.none } as @Sendable () -> Optional<Int?>", { Optional<Int?>.none } as @Sendable () -> Optional<Int?>)
        добавить("Swift.Optional<Int?>.some(Int?)", "Optional<Int?>", "{ Optional<Int?>.some($0) } as @Sendable (Int?) -> Optional<Int?>", { Optional<Int?>.some($0) } as @Sendable (Int?) -> Optional<Int?>)
    }

    private mutating func часть768() {
        добавить("Swift.String.UTF16View.count(String.UTF16View)", "Int", "{ $0.count } as @Sendable (String.UTF16View) -> Int", { $0.count } as @Sendable (String.UTF16View) -> Int)
        добавить("Swift.String.UTF16View.isEmpty(String.UTF16View)", "Bool", "{ $0.isEmpty } as @Sendable (String.UTF16View) -> Bool", { $0.isEmpty } as @Sendable (String.UTF16View) -> Bool)
        добавить("Swift.String.UTF8View.count(String.UTF8View)", "Int", "{ $0.count } as @Sendable (String.UTF8View) -> Int", { $0.count } as @Sendable (String.UTF8View) -> Int)
        добавить("Swift.String.UTF8View.isEmpty(String.UTF8View)", "Bool", "{ $0.isEmpty } as @Sendable (String.UTF8View) -> Bool", { $0.isEmpty } as @Sendable (String.UTF8View) -> Bool)
        добавить("Swift.String.UnicodeScalarView.count(String.UnicodeScalarView)", "Int", "{ $0.count } as @Sendable (String.UnicodeScalarView) -> Int", { $0.count } as @Sendable (String.UnicodeScalarView) -> Int)
        добавить("Swift.String.UnicodeScalarView.isEmpty(String.UnicodeScalarView)", "Bool", "{ $0.isEmpty } as @Sendable (String.UnicodeScalarView) -> Bool", { $0.isEmpty } as @Sendable (String.UnicodeScalarView) -> Bool)
        добавить("Swift.String.count(String)", "Int", "{ $0.count } as @Sendable (String) -> Int", { $0.count } as @Sendable (String) -> Int)
        добавить("Swift.String.debugDescription(String)", "String", "{ $0.debugDescription } as @Sendable (String) -> String", { $0.debugDescription } as @Sendable (String) -> String)
        добавить("Swift.String.description(String)", "String", "{ $0.description } as @Sendable (String) -> String", { $0.description } as @Sendable (String) -> String)
        добавить("Swift.String.distance(String,String.Index,String.Index)", "Int", "{ $0.distance(from: $1, to: $2) } as @Sendable (String, String.Index, String.Index) -> Int", { $0.distance(from: $1, to: $2) } as @Sendable (String, String.Index, String.Index) -> Int)
        добавить("Swift.String.endIndex(String)", "String.Index", "{ $0.endIndex } as @Sendable (String) -> String.Index", { $0.endIndex } as @Sendable (String) -> String.Index)
        добавить("Swift.String.hasPrefix(String,String)", "Bool", "{ $0.hasPrefix($1) } as @Sendable (String, String) -> Bool", { $0.hasPrefix($1) } as @Sendable (String, String) -> Bool)
        добавить("Swift.String.hasSuffix(String,String)", "Bool", "{ $0.hasSuffix($1) } as @Sendable (String, String) -> Bool", { $0.hasSuffix($1) } as @Sendable (String, String) -> Bool)
        добавить("Swift.String.index(String,after:String.Index)", "String.Index", "{ $0.index(after: $1) } as @Sendable (String, String.Index) -> String.Index", { $0.index(after: $1) } as @Sendable (String, String.Index) -> String.Index)
        добавить("Swift.String.index(String,before:String.Index)", "String.Index", "{ $0.index(before: $1) } as @Sendable (String, String.Index) -> String.Index", { $0.index(before: $1) } as @Sendable (String, String.Index) -> String.Index)
        добавить("Swift.String.init()", "String", "{ String() } as @Sendable () -> String", { String() } as @Sendable () -> String)
        добавить("Swift.String.init(stringLiteral:String)", "String", "{ String(stringLiteral: $0) } as @Sendable (String) -> String", { String(stringLiteral: $0) } as @Sendable (String) -> String)
        добавить("Swift.String.isEmpty(String)", "Bool", "{ $0.isEmpty } as @Sendable (String) -> Bool", { $0.isEmpty } as @Sendable (String) -> Bool)
        добавить("Swift.String.lowercased(String)", "String", "{ $0.lowercased() } as @Sendable (String) -> String", { $0.lowercased() } as @Sendable (String) -> String)
        добавить("Swift.String.startIndex(String)", "String.Index", "{ $0.startIndex } as @Sendable (String) -> String.Index", { $0.startIndex } as @Sendable (String) -> String.Index)
        добавить("Swift.String.underestimatedCount(String)", "Int", "{ $0.underestimatedCount } as @Sendable (String) -> Int", { $0.underestimatedCount } as @Sendable (String) -> Int)
        добавить("Swift.String.unicodeScalars(String)", "String.UnicodeScalarView", "{ $0.unicodeScalars } as @Sendable (String) -> String.UnicodeScalarView", { $0.unicodeScalars } as @Sendable (String) -> String.UnicodeScalarView)
        добавить("Swift.String.uppercased(String)", "String", "{ $0.uppercased() } as @Sendable (String) -> String", { $0.uppercased() } as @Sendable (String) -> String)
        добавить("Swift.String.utf16(String)", "String.UTF16View", "{ $0.utf16 } as @Sendable (String) -> String.UTF16View", { $0.utf16 } as @Sendable (String) -> String.UTF16View)
        добавить("Swift.String.utf8(String)", "String.UTF8View", "{ $0.utf8 } as @Sendable (String) -> String.UTF8View", { $0.utf8 } as @Sendable (String) -> String.UTF8View)
        добавить("Swift.UInt.!=(UInt,UInt)", "Bool", "{ $0 != $1 } as @Sendable (UInt, UInt) -> Bool", { $0 != $1 } as @Sendable (UInt, UInt) -> Bool)
        добавить("Swift.UInt.%(UInt,UInt)", "UInt", "{ $0 % $1 } as @Sendable (UInt, UInt) -> UInt", { $0 % $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.%=(UInt,UInt) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 %= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.&(UInt,UInt)", "UInt", "{ $0 & $1 } as @Sendable (UInt, UInt) -> UInt", { $0 & $1 } as @Sendable (UInt, UInt) -> UInt)
        добавить("Swift.UInt.&*(UInt,UInt)", "UInt", "{ $0 &* $1 } as @Sendable (UInt, UInt) -> UInt", { $0 &* $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.&*=(UInt,UInt) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 &*= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.&+(UInt,UInt)", "UInt", "{ $0 &+ $1 } as @Sendable (UInt, UInt) -> UInt", { $0 &+ $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.&+=(UInt,UInt) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 &+= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.&-(UInt,UInt)", "UInt", "{ $0 &- $1 } as @Sendable (UInt, UInt) -> UInt", { $0 &- $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.&-=(UInt,UInt) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 &-= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.&<<(UInt,UInt)", "UInt", "{ $0 &<< $1 } as @Sendable (UInt, UInt) -> UInt", { $0 &<< $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.&<<=(UInt,UInt) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 &<<= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавитьИзменение("Swift.UInt.&=(UInt,UInt) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 &= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.&>>(UInt,UInt)", "UInt", "{ $0 &>> $1 } as @Sendable (UInt, UInt) -> UInt", { $0 &>> $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.&>>=(UInt,UInt) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 &>>= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.*(UInt,UInt)", "UInt", "{ $0 * $1 } as @Sendable (UInt, UInt) -> UInt", { $0 * $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.*=(UInt,UInt) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 *= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.+(UInt)", "UInt", "{ +$0 } as @Sendable (UInt) -> UInt", { +$0 } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.+(UInt,UInt)", "UInt", "{ $0 + $1 } as @Sendable (UInt, UInt) -> UInt", { $0 + $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.+=(UInt,UInt) mutating", "Void", "{ $0 += $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 += $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.-(UInt,UInt)", "UInt", "{ $0 - $1 } as @Sendable (UInt, UInt) -> UInt", { $0 - $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.-=(UInt,UInt) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 -= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt./(UInt,UInt)", "UInt", "{ $0 / $1 } as @Sendable (UInt, UInt) -> UInt", { $0 / $1 } as @Sendable (UInt, UInt) -> UInt)
    }

    private mutating func часть816() {
        добавитьИзменение("Swift.UInt./=(UInt,UInt) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 /= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.<(UInt,UInt)", "Bool", "{ $0 < $1 } as @Sendable (UInt, UInt) -> Bool", { $0 < $1 } as @Sendable (UInt, UInt) -> Bool)
        добавить("Swift.UInt.<=(UInt,UInt)", "Bool", "{ $0 <= $1 } as @Sendable (UInt, UInt) -> Bool", { $0 <= $1 } as @Sendable (UInt, UInt) -> Bool)
        добавить("Swift.UInt.==(UInt,UInt)", "Bool", "{ $0 == $1 } as @Sendable (UInt, UInt) -> Bool", { $0 == $1 } as @Sendable (UInt, UInt) -> Bool)
        добавить("Swift.UInt.>(UInt,UInt)", "Bool", "{ $0 > $1 } as @Sendable (UInt, UInt) -> Bool", { $0 > $1 } as @Sendable (UInt, UInt) -> Bool)
        добавить("Swift.UInt.>=(UInt,UInt)", "Bool", "{ $0 >= $1 } as @Sendable (UInt, UInt) -> Bool", { $0 >= $1 } as @Sendable (UInt, UInt) -> Bool)
        добавить("Swift.UInt.^(UInt,UInt)", "UInt", "{ $0 ^ $1 } as @Sendable (UInt, UInt) -> UInt", { $0 ^ $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.^=(UInt,UInt) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 ^= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.bigEndian(UInt)", "UInt", "{ $0.bigEndian } as @Sendable (UInt) -> UInt", { $0.bigEndian } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.bitWidth()", "Int", "{ UInt.bitWidth } as @Sendable () -> Int", { UInt.bitWidth } as @Sendable () -> Int)
        добавить("Swift.UInt.bitWidth(UInt)", "Int", "{ $0.bitWidth } as @Sendable (UInt) -> Int", { $0.bitWidth } as @Sendable (UInt) -> Int)
        добавить("Swift.UInt.byteSwapped(UInt)", "UInt", "{ $0.byteSwapped } as @Sendable (UInt) -> UInt", { $0.byteSwapped } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.description(UInt)", "String", "{ $0.description } as @Sendable (UInt) -> String", { $0.description } as @Sendable (UInt) -> String)
        добавить("Swift.UInt.init()", "UInt", "{ UInt() } as @Sendable () -> UInt", { UInt() } as @Sendable () -> UInt)
        добавить("Swift.UInt.init(String)", "UInt?", "{ UInt($0) } as @Sendable (String) -> UInt?", { UInt($0) } as @Sendable (String) -> UInt?)
        добавить("Swift.UInt.init(bigEndian:UInt)", "UInt", "{ UInt(bigEndian: $0) } as @Sendable (UInt) -> UInt", { UInt(bigEndian: $0) } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.init(bitPattern:Int)", "UInt", "{ UInt(bitPattern: $0) } as @Sendable (Int) -> UInt", { UInt(bitPattern: $0) } as @Sendable (Int) -> UInt)
        добавить("Swift.UInt.init(exactly:Double)", "UInt?", "{ UInt(exactly: $0) } as @Sendable (Double) -> UInt?", { UInt(exactly: $0) } as @Sendable (Double) -> UInt?)
        добавить("Swift.UInt.init(exactly:Float)", "UInt?", "{ UInt(exactly: $0) } as @Sendable (Float) -> UInt?", { UInt(exactly: $0) } as @Sendable (Float) -> UInt?)
        #if arch(arm64)
        добавить("Swift.UInt.init(exactly:Float16)", "UInt?", "{ UInt(exactly: $0) } as @Sendable (Float16) -> UInt?", { UInt(exactly: $0) } as @Sendable (Float16) -> UInt?)
        #endif
        добавить("Swift.UInt.init(integerLiteral:UInt)", "UInt", "{ UInt(integerLiteral: $0) } as @Sendable (UInt) -> UInt", { UInt(integerLiteral: $0) } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.init(littleEndian:UInt)", "UInt", "{ UInt(littleEndian: $0) } as @Sendable (UInt) -> UInt", { UInt(littleEndian: $0) } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.isMultiple(UInt,UInt)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (UInt, UInt) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (UInt, UInt) -> Bool)
        добавить("Swift.UInt.isSigned()", "Bool", "{ UInt.isSigned } as @Sendable () -> Bool", { UInt.isSigned } as @Sendable () -> Bool)
        добавить("Swift.UInt.leadingZeroBitCount(UInt)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (UInt) -> Int", { $0.leadingZeroBitCount } as @Sendable (UInt) -> Int)
        добавить("Swift.UInt.littleEndian(UInt)", "UInt", "{ $0.littleEndian } as @Sendable (UInt) -> UInt", { $0.littleEndian } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.magnitude(UInt)", "UInt", "{ $0.magnitude } as @Sendable (UInt) -> UInt", { $0.magnitude } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.max()", "UInt", "{ UInt.max } as @Sendable () -> UInt", { UInt.max } as @Sendable () -> UInt)
        добавить("Swift.UInt.min()", "UInt", "{ UInt.min } as @Sendable () -> UInt", { UInt.min } as @Sendable () -> UInt)
        добавить("Swift.UInt.nonzeroBitCount(UInt)", "Int", "{ $0.nonzeroBitCount } as @Sendable (UInt) -> Int", { $0.nonzeroBitCount } as @Sendable (UInt) -> Int)
        добавить("Swift.UInt.signum(UInt)", "UInt", "{ $0.signum() } as @Sendable (UInt) -> UInt", { $0.signum() } as @Sendable (UInt) -> UInt)
        добавить("Swift.UInt.trailingZeroBitCount(UInt)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (UInt) -> Int", { $0.trailingZeroBitCount } as @Sendable (UInt) -> Int)
        добавить("Swift.UInt.zero()", "UInt", "{ UInt.zero } as @Sendable () -> UInt", { UInt.zero } as @Sendable () -> UInt)
        добавить("Swift.UInt.|(UInt,UInt)", "UInt", "{ $0 | $1 } as @Sendable (UInt, UInt) -> UInt", { $0 | $1 } as @Sendable (UInt, UInt) -> UInt)
        добавитьИзменение("Swift.UInt.|=(UInt,UInt) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout UInt, UInt) -> Void", { $0 |= $1 } as @Sendable (inout UInt, UInt) -> Void)
        добавить("Swift.UInt.~(UInt)", "UInt", "{ ~$0 } as @Sendable (UInt) -> UInt", { ~$0 } as @Sendable (UInt) -> UInt)
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.bigEndian(UInt128)", "UInt128", "{ $0.bigEndian } as @Sendable (UInt128) -> UInt128", { $0.bigEndian } as @Sendable (UInt128) -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.bitWidth()", "Int", "{ UInt128.bitWidth } as @Sendable () -> Int", { UInt128.bitWidth } as @Sendable () -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.bitWidth(UInt128)", "Int", "{ $0.bitWidth } as @Sendable (UInt128) -> Int", { $0.bitWidth } as @Sendable (UInt128) -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.byteSwapped(UInt128)", "UInt128", "{ $0.byteSwapped } as @Sendable (UInt128) -> UInt128", { $0.byteSwapped } as @Sendable (UInt128) -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.description(UInt128)", "String", "{ $0.description } as @Sendable (UInt128) -> String", { $0.description } as @Sendable (UInt128) -> String, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.init()", "UInt128", "{ UInt128() } as @Sendable () -> UInt128", { UInt128() } as @Sendable () -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.init(String)", "UInt128?", "{ UInt128($0) } as @Sendable (String) -> UInt128?", { UInt128($0) } as @Sendable (String) -> UInt128?, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.init(bigEndian:UInt128)", "UInt128", "{ UInt128(bigEndian: $0) } as @Sendable (UInt128) -> UInt128", { UInt128(bigEndian: $0) } as @Sendable (UInt128) -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.init(bitPattern:Int128)", "UInt128", "{ UInt128(bitPattern: $0) } as @Sendable (Int128) -> UInt128", { UInt128(bitPattern: $0) } as @Sendable (Int128) -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.init(integerLiteral:UInt128)", "UInt128", "{ UInt128(integerLiteral: $0) } as @Sendable (UInt128) -> UInt128", { UInt128(integerLiteral: $0) } as @Sendable (UInt128) -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.init(littleEndian:UInt128)", "UInt128", "{ UInt128(littleEndian: $0) } as @Sendable (UInt128) -> UInt128", { UInt128(littleEndian: $0) } as @Sendable (UInt128) -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.isMultiple(UInt128,UInt128)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (UInt128, UInt128) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (UInt128, UInt128) -> Bool, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
    }

    private mutating func часть864() {
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.isSigned()", "Bool", "{ UInt128.isSigned } as @Sendable () -> Bool", { UInt128.isSigned } as @Sendable () -> Bool, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.leadingZeroBitCount(UInt128)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (UInt128) -> Int", { $0.leadingZeroBitCount } as @Sendable (UInt128) -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.littleEndian(UInt128)", "UInt128", "{ $0.littleEndian } as @Sendable (UInt128) -> UInt128", { $0.littleEndian } as @Sendable (UInt128) -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.max()", "UInt128", "{ UInt128.max } as @Sendable () -> UInt128", { UInt128.max } as @Sendable () -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.min()", "UInt128", "{ UInt128.min } as @Sendable () -> UInt128", { UInt128.min } as @Sendable () -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.nonzeroBitCount(UInt128)", "Int", "{ $0.nonzeroBitCount } as @Sendable (UInt128) -> Int", { $0.nonzeroBitCount } as @Sendable (UInt128) -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.signum(UInt128)", "UInt128", "{ $0.signum() } as @Sendable (UInt128) -> UInt128", { $0.signum() } as @Sendable (UInt128) -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.trailingZeroBitCount(UInt128)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (UInt128) -> Int", { $0.trailingZeroBitCount } as @Sendable (UInt128) -> Int, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        добавить("Swift.UInt128.zero()", "UInt128", "{ UInt128.zero } as @Sendable () -> UInt128", { UInt128.zero } as @Sendable () -> UInt128, начинаяСMacOS: "15.0", условиеApple: "macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0")
        }
        добавить("Swift.UInt16.!=(UInt16,UInt16)", "Bool", "{ $0 != $1 } as @Sendable (UInt16, UInt16) -> Bool", { $0 != $1 } as @Sendable (UInt16, UInt16) -> Bool)
        добавить("Swift.UInt16.%(UInt16,UInt16)", "UInt16", "{ $0 % $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 % $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.%=(UInt16,UInt16) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 %= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.&(UInt16,UInt16)", "UInt16", "{ $0 & $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 & $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавить("Swift.UInt16.&*(UInt16,UInt16)", "UInt16", "{ $0 &* $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 &* $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.&*=(UInt16,UInt16) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 &*= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.&+(UInt16,UInt16)", "UInt16", "{ $0 &+ $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 &+ $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.&+=(UInt16,UInt16) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 &+= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.&-(UInt16,UInt16)", "UInt16", "{ $0 &- $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 &- $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.&-=(UInt16,UInt16) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 &-= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.&<<(UInt16,UInt16)", "UInt16", "{ $0 &<< $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 &<< $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.&<<=(UInt16,UInt16) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 &<<= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавитьИзменение("Swift.UInt16.&=(UInt16,UInt16) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 &= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.&>>(UInt16,UInt16)", "UInt16", "{ $0 &>> $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 &>> $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.&>>=(UInt16,UInt16) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 &>>= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.*(UInt16,UInt16)", "UInt16", "{ $0 * $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 * $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.*=(UInt16,UInt16) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 *= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.+(UInt16)", "UInt16", "{ +$0 } as @Sendable (UInt16) -> UInt16", { +$0 } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt16.+(UInt16,UInt16)", "UInt16", "{ $0 + $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 + $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.+=(UInt16,UInt16) mutating", "Void", "{ $0 += $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 += $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.-(UInt16,UInt16)", "UInt16", "{ $0 - $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 - $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.-=(UInt16,UInt16) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 -= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16./(UInt16,UInt16)", "UInt16", "{ $0 / $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 / $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16./=(UInt16,UInt16) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 /= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.<(UInt16,UInt16)", "Bool", "{ $0 < $1 } as @Sendable (UInt16, UInt16) -> Bool", { $0 < $1 } as @Sendable (UInt16, UInt16) -> Bool)
        добавить("Swift.UInt16.<=(UInt16,UInt16)", "Bool", "{ $0 <= $1 } as @Sendable (UInt16, UInt16) -> Bool", { $0 <= $1 } as @Sendable (UInt16, UInt16) -> Bool)
        добавить("Swift.UInt16.==(UInt16,UInt16)", "Bool", "{ $0 == $1 } as @Sendable (UInt16, UInt16) -> Bool", { $0 == $1 } as @Sendable (UInt16, UInt16) -> Bool)
        добавить("Swift.UInt16.>(UInt16,UInt16)", "Bool", "{ $0 > $1 } as @Sendable (UInt16, UInt16) -> Bool", { $0 > $1 } as @Sendable (UInt16, UInt16) -> Bool)
        добавить("Swift.UInt16.>=(UInt16,UInt16)", "Bool", "{ $0 >= $1 } as @Sendable (UInt16, UInt16) -> Bool", { $0 >= $1 } as @Sendable (UInt16, UInt16) -> Bool)
        добавить("Swift.UInt16.^(UInt16,UInt16)", "UInt16", "{ $0 ^ $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 ^ $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.^=(UInt16,UInt16) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 ^= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.bigEndian(UInt16)", "UInt16", "{ $0.bigEndian } as @Sendable (UInt16) -> UInt16", { $0.bigEndian } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt16.bitWidth()", "Int", "{ UInt16.bitWidth } as @Sendable () -> Int", { UInt16.bitWidth } as @Sendable () -> Int)
        добавить("Swift.UInt16.bitWidth(UInt16)", "Int", "{ $0.bitWidth } as @Sendable (UInt16) -> Int", { $0.bitWidth } as @Sendable (UInt16) -> Int)
        добавить("Swift.UInt16.byteSwapped(UInt16)", "UInt16", "{ $0.byteSwapped } as @Sendable (UInt16) -> UInt16", { $0.byteSwapped } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt16.description(UInt16)", "String", "{ $0.description } as @Sendable (UInt16) -> String", { $0.description } as @Sendable (UInt16) -> String)
        добавить("Swift.UInt16.init()", "UInt16", "{ UInt16() } as @Sendable () -> UInt16", { UInt16() } as @Sendable () -> UInt16)
        добавить("Swift.UInt16.init(String)", "UInt16?", "{ UInt16($0) } as @Sendable (String) -> UInt16?", { UInt16($0) } as @Sendable (String) -> UInt16?)
        добавить("Swift.UInt16.init(bigEndian:UInt16)", "UInt16", "{ UInt16(bigEndian: $0) } as @Sendable (UInt16) -> UInt16", { UInt16(bigEndian: $0) } as @Sendable (UInt16) -> UInt16)
    }

    private mutating func часть912() {
        добавить("Swift.UInt16.init(bitPattern:Int16)", "UInt16", "{ UInt16(bitPattern: $0) } as @Sendable (Int16) -> UInt16", { UInt16(bitPattern: $0) } as @Sendable (Int16) -> UInt16)
        добавить("Swift.UInt16.init(exactly:Double)", "UInt16?", "{ UInt16(exactly: $0) } as @Sendable (Double) -> UInt16?", { UInt16(exactly: $0) } as @Sendable (Double) -> UInt16?)
        добавить("Swift.UInt16.init(exactly:Float)", "UInt16?", "{ UInt16(exactly: $0) } as @Sendable (Float) -> UInt16?", { UInt16(exactly: $0) } as @Sendable (Float) -> UInt16?)
        #if arch(arm64)
        добавить("Swift.UInt16.init(exactly:Float16)", "UInt16?", "{ UInt16(exactly: $0) } as @Sendable (Float16) -> UInt16?", { UInt16(exactly: $0) } as @Sendable (Float16) -> UInt16?)
        #endif
        добавить("Swift.UInt16.init(integerLiteral:UInt16)", "UInt16", "{ UInt16(integerLiteral: $0) } as @Sendable (UInt16) -> UInt16", { UInt16(integerLiteral: $0) } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt16.init(littleEndian:UInt16)", "UInt16", "{ UInt16(littleEndian: $0) } as @Sendable (UInt16) -> UInt16", { UInt16(littleEndian: $0) } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt16.isMultiple(UInt16,UInt16)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (UInt16, UInt16) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (UInt16, UInt16) -> Bool)
        добавить("Swift.UInt16.isSigned()", "Bool", "{ UInt16.isSigned } as @Sendable () -> Bool", { UInt16.isSigned } as @Sendable () -> Bool)
        добавить("Swift.UInt16.leadingZeroBitCount(UInt16)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (UInt16) -> Int", { $0.leadingZeroBitCount } as @Sendable (UInt16) -> Int)
        добавить("Swift.UInt16.littleEndian(UInt16)", "UInt16", "{ $0.littleEndian } as @Sendable (UInt16) -> UInt16", { $0.littleEndian } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt16.magnitude(UInt16)", "UInt16", "{ $0.magnitude } as @Sendable (UInt16) -> UInt16", { $0.magnitude } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt16.max()", "UInt16", "{ UInt16.max } as @Sendable () -> UInt16", { UInt16.max } as @Sendable () -> UInt16)
        добавить("Swift.UInt16.min()", "UInt16", "{ UInt16.min } as @Sendable () -> UInt16", { UInt16.min } as @Sendable () -> UInt16)
        добавить("Swift.UInt16.nonzeroBitCount(UInt16)", "Int", "{ $0.nonzeroBitCount } as @Sendable (UInt16) -> Int", { $0.nonzeroBitCount } as @Sendable (UInt16) -> Int)
        добавить("Swift.UInt16.signum(UInt16)", "UInt16", "{ $0.signum() } as @Sendable (UInt16) -> UInt16", { $0.signum() } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt16.trailingZeroBitCount(UInt16)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (UInt16) -> Int", { $0.trailingZeroBitCount } as @Sendable (UInt16) -> Int)
        добавить("Swift.UInt16.zero()", "UInt16", "{ UInt16.zero } as @Sendable () -> UInt16", { UInt16.zero } as @Sendable () -> UInt16)
        добавить("Swift.UInt16.|(UInt16,UInt16)", "UInt16", "{ $0 | $1 } as @Sendable (UInt16, UInt16) -> UInt16", { $0 | $1 } as @Sendable (UInt16, UInt16) -> UInt16)
        добавитьИзменение("Swift.UInt16.|=(UInt16,UInt16) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout UInt16, UInt16) -> Void", { $0 |= $1 } as @Sendable (inout UInt16, UInt16) -> Void)
        добавить("Swift.UInt16.~(UInt16)", "UInt16", "{ ~$0 } as @Sendable (UInt16) -> UInt16", { ~$0 } as @Sendable (UInt16) -> UInt16)
        добавить("Swift.UInt32.!=(UInt32,UInt32)", "Bool", "{ $0 != $1 } as @Sendable (UInt32, UInt32) -> Bool", { $0 != $1 } as @Sendable (UInt32, UInt32) -> Bool)
        добавить("Swift.UInt32.%(UInt32,UInt32)", "UInt32", "{ $0 % $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 % $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.%=(UInt32,UInt32) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 %= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.&(UInt32,UInt32)", "UInt32", "{ $0 & $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 & $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавить("Swift.UInt32.&*(UInt32,UInt32)", "UInt32", "{ $0 &* $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 &* $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.&*=(UInt32,UInt32) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 &*= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.&+(UInt32,UInt32)", "UInt32", "{ $0 &+ $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 &+ $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.&+=(UInt32,UInt32) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 &+= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.&-(UInt32,UInt32)", "UInt32", "{ $0 &- $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 &- $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.&-=(UInt32,UInt32) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 &-= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.&<<(UInt32,UInt32)", "UInt32", "{ $0 &<< $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 &<< $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.&<<=(UInt32,UInt32) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 &<<= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавитьИзменение("Swift.UInt32.&=(UInt32,UInt32) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 &= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.&>>(UInt32,UInt32)", "UInt32", "{ $0 &>> $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 &>> $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.&>>=(UInt32,UInt32) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 &>>= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.*(UInt32,UInt32)", "UInt32", "{ $0 * $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 * $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.*=(UInt32,UInt32) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 *= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.+(UInt32)", "UInt32", "{ +$0 } as @Sendable (UInt32) -> UInt32", { +$0 } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.+(UInt32,UInt32)", "UInt32", "{ $0 + $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 + $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.+=(UInt32,UInt32) mutating", "Void", "{ $0 += $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 += $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.-(UInt32,UInt32)", "UInt32", "{ $0 - $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 - $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.-=(UInt32,UInt32) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 -= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32./(UInt32,UInt32)", "UInt32", "{ $0 / $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 / $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32./=(UInt32,UInt32) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 /= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.<(UInt32,UInt32)", "Bool", "{ $0 < $1 } as @Sendable (UInt32, UInt32) -> Bool", { $0 < $1 } as @Sendable (UInt32, UInt32) -> Bool)
        добавить("Swift.UInt32.<=(UInt32,UInt32)", "Bool", "{ $0 <= $1 } as @Sendable (UInt32, UInt32) -> Bool", { $0 <= $1 } as @Sendable (UInt32, UInt32) -> Bool)
        добавить("Swift.UInt32.==(UInt32,UInt32)", "Bool", "{ $0 == $1 } as @Sendable (UInt32, UInt32) -> Bool", { $0 == $1 } as @Sendable (UInt32, UInt32) -> Bool)
        добавить("Swift.UInt32.>(UInt32,UInt32)", "Bool", "{ $0 > $1 } as @Sendable (UInt32, UInt32) -> Bool", { $0 > $1 } as @Sendable (UInt32, UInt32) -> Bool)
    }

    private mutating func часть960() {
        добавить("Swift.UInt32.>=(UInt32,UInt32)", "Bool", "{ $0 >= $1 } as @Sendable (UInt32, UInt32) -> Bool", { $0 >= $1 } as @Sendable (UInt32, UInt32) -> Bool)
        добавить("Swift.UInt32.^(UInt32,UInt32)", "UInt32", "{ $0 ^ $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 ^ $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.^=(UInt32,UInt32) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 ^= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.bigEndian(UInt32)", "UInt32", "{ $0.bigEndian } as @Sendable (UInt32) -> UInt32", { $0.bigEndian } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.bitWidth()", "Int", "{ UInt32.bitWidth } as @Sendable () -> Int", { UInt32.bitWidth } as @Sendable () -> Int)
        добавить("Swift.UInt32.bitWidth(UInt32)", "Int", "{ $0.bitWidth } as @Sendable (UInt32) -> Int", { $0.bitWidth } as @Sendable (UInt32) -> Int)
        добавить("Swift.UInt32.byteSwapped(UInt32)", "UInt32", "{ $0.byteSwapped } as @Sendable (UInt32) -> UInt32", { $0.byteSwapped } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.description(UInt32)", "String", "{ $0.description } as @Sendable (UInt32) -> String", { $0.description } as @Sendable (UInt32) -> String)
        добавить("Swift.UInt32.init()", "UInt32", "{ UInt32() } as @Sendable () -> UInt32", { UInt32() } as @Sendable () -> UInt32)
        добавить("Swift.UInt32.init(String)", "UInt32?", "{ UInt32($0) } as @Sendable (String) -> UInt32?", { UInt32($0) } as @Sendable (String) -> UInt32?)
        добавить("Swift.UInt32.init(bigEndian:UInt32)", "UInt32", "{ UInt32(bigEndian: $0) } as @Sendable (UInt32) -> UInt32", { UInt32(bigEndian: $0) } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.init(bitPattern:Int32)", "UInt32", "{ UInt32(bitPattern: $0) } as @Sendable (Int32) -> UInt32", { UInt32(bitPattern: $0) } as @Sendable (Int32) -> UInt32)
        добавить("Swift.UInt32.init(exactly:Double)", "UInt32?", "{ UInt32(exactly: $0) } as @Sendable (Double) -> UInt32?", { UInt32(exactly: $0) } as @Sendable (Double) -> UInt32?)
        добавить("Swift.UInt32.init(exactly:Float)", "UInt32?", "{ UInt32(exactly: $0) } as @Sendable (Float) -> UInt32?", { UInt32(exactly: $0) } as @Sendable (Float) -> UInt32?)
        #if arch(arm64)
        добавить("Swift.UInt32.init(exactly:Float16)", "UInt32?", "{ UInt32(exactly: $0) } as @Sendable (Float16) -> UInt32?", { UInt32(exactly: $0) } as @Sendable (Float16) -> UInt32?)
        #endif
        добавить("Swift.UInt32.init(integerLiteral:UInt32)", "UInt32", "{ UInt32(integerLiteral: $0) } as @Sendable (UInt32) -> UInt32", { UInt32(integerLiteral: $0) } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.init(littleEndian:UInt32)", "UInt32", "{ UInt32(littleEndian: $0) } as @Sendable (UInt32) -> UInt32", { UInt32(littleEndian: $0) } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.isMultiple(UInt32,UInt32)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (UInt32, UInt32) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (UInt32, UInt32) -> Bool)
        добавить("Swift.UInt32.isSigned()", "Bool", "{ UInt32.isSigned } as @Sendable () -> Bool", { UInt32.isSigned } as @Sendable () -> Bool)
        добавить("Swift.UInt32.leadingZeroBitCount(UInt32)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (UInt32) -> Int", { $0.leadingZeroBitCount } as @Sendable (UInt32) -> Int)
        добавить("Swift.UInt32.littleEndian(UInt32)", "UInt32", "{ $0.littleEndian } as @Sendable (UInt32) -> UInt32", { $0.littleEndian } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.magnitude(UInt32)", "UInt32", "{ $0.magnitude } as @Sendable (UInt32) -> UInt32", { $0.magnitude } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.max()", "UInt32", "{ UInt32.max } as @Sendable () -> UInt32", { UInt32.max } as @Sendable () -> UInt32)
        добавить("Swift.UInt32.min()", "UInt32", "{ UInt32.min } as @Sendable () -> UInt32", { UInt32.min } as @Sendable () -> UInt32)
        добавить("Swift.UInt32.nonzeroBitCount(UInt32)", "Int", "{ $0.nonzeroBitCount } as @Sendable (UInt32) -> Int", { $0.nonzeroBitCount } as @Sendable (UInt32) -> Int)
        добавить("Swift.UInt32.signum(UInt32)", "UInt32", "{ $0.signum() } as @Sendable (UInt32) -> UInt32", { $0.signum() } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt32.trailingZeroBitCount(UInt32)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (UInt32) -> Int", { $0.trailingZeroBitCount } as @Sendable (UInt32) -> Int)
        добавить("Swift.UInt32.zero()", "UInt32", "{ UInt32.zero } as @Sendable () -> UInt32", { UInt32.zero } as @Sendable () -> UInt32)
        добавить("Swift.UInt32.|(UInt32,UInt32)", "UInt32", "{ $0 | $1 } as @Sendable (UInt32, UInt32) -> UInt32", { $0 | $1 } as @Sendable (UInt32, UInt32) -> UInt32)
        добавитьИзменение("Swift.UInt32.|=(UInt32,UInt32) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout UInt32, UInt32) -> Void", { $0 |= $1 } as @Sendable (inout UInt32, UInt32) -> Void)
        добавить("Swift.UInt32.~(UInt32)", "UInt32", "{ ~$0 } as @Sendable (UInt32) -> UInt32", { ~$0 } as @Sendable (UInt32) -> UInt32)
        добавить("Swift.UInt64.!=(UInt64,UInt64)", "Bool", "{ $0 != $1 } as @Sendable (UInt64, UInt64) -> Bool", { $0 != $1 } as @Sendable (UInt64, UInt64) -> Bool)
        добавить("Swift.UInt64.%(UInt64,UInt64)", "UInt64", "{ $0 % $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 % $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.%=(UInt64,UInt64) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 %= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.&(UInt64,UInt64)", "UInt64", "{ $0 & $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 & $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавить("Swift.UInt64.&*(UInt64,UInt64)", "UInt64", "{ $0 &* $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 &* $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.&*=(UInt64,UInt64) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 &*= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.&+(UInt64,UInt64)", "UInt64", "{ $0 &+ $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 &+ $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.&+=(UInt64,UInt64) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 &+= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.&-(UInt64,UInt64)", "UInt64", "{ $0 &- $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 &- $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.&-=(UInt64,UInt64) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 &-= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.&<<(UInt64,UInt64)", "UInt64", "{ $0 &<< $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 &<< $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.&<<=(UInt64,UInt64) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 &<<= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавитьИзменение("Swift.UInt64.&=(UInt64,UInt64) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 &= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.&>>(UInt64,UInt64)", "UInt64", "{ $0 &>> $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 &>> $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.&>>=(UInt64,UInt64) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 &>>= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.*(UInt64,UInt64)", "UInt64", "{ $0 * $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 * $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.*=(UInt64,UInt64) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 *= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
    }

    private mutating func часть1008() {
        добавить("Swift.UInt64.+(UInt64)", "UInt64", "{ +$0 } as @Sendable (UInt64) -> UInt64", { +$0 } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.+(UInt64,UInt64)", "UInt64", "{ $0 + $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 + $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.+=(UInt64,UInt64) mutating", "Void", "{ $0 += $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 += $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.-(UInt64,UInt64)", "UInt64", "{ $0 - $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 - $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.-=(UInt64,UInt64) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 -= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64./(UInt64,UInt64)", "UInt64", "{ $0 / $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 / $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64./=(UInt64,UInt64) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 /= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.<(UInt64,UInt64)", "Bool", "{ $0 < $1 } as @Sendable (UInt64, UInt64) -> Bool", { $0 < $1 } as @Sendable (UInt64, UInt64) -> Bool)
        добавить("Swift.UInt64.<=(UInt64,UInt64)", "Bool", "{ $0 <= $1 } as @Sendable (UInt64, UInt64) -> Bool", { $0 <= $1 } as @Sendable (UInt64, UInt64) -> Bool)
        добавить("Swift.UInt64.==(UInt64,UInt64)", "Bool", "{ $0 == $1 } as @Sendable (UInt64, UInt64) -> Bool", { $0 == $1 } as @Sendable (UInt64, UInt64) -> Bool)
        добавить("Swift.UInt64.>(UInt64,UInt64)", "Bool", "{ $0 > $1 } as @Sendable (UInt64, UInt64) -> Bool", { $0 > $1 } as @Sendable (UInt64, UInt64) -> Bool)
        добавить("Swift.UInt64.>=(UInt64,UInt64)", "Bool", "{ $0 >= $1 } as @Sendable (UInt64, UInt64) -> Bool", { $0 >= $1 } as @Sendable (UInt64, UInt64) -> Bool)
        добавить("Swift.UInt64.^(UInt64,UInt64)", "UInt64", "{ $0 ^ $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 ^ $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.^=(UInt64,UInt64) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 ^= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.bigEndian(UInt64)", "UInt64", "{ $0.bigEndian } as @Sendable (UInt64) -> UInt64", { $0.bigEndian } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.bitWidth()", "Int", "{ UInt64.bitWidth } as @Sendable () -> Int", { UInt64.bitWidth } as @Sendable () -> Int)
        добавить("Swift.UInt64.bitWidth(UInt64)", "Int", "{ $0.bitWidth } as @Sendable (UInt64) -> Int", { $0.bitWidth } as @Sendable (UInt64) -> Int)
        добавить("Swift.UInt64.byteSwapped(UInt64)", "UInt64", "{ $0.byteSwapped } as @Sendable (UInt64) -> UInt64", { $0.byteSwapped } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.description(UInt64)", "String", "{ $0.description } as @Sendable (UInt64) -> String", { $0.description } as @Sendable (UInt64) -> String)
        добавить("Swift.UInt64.init()", "UInt64", "{ UInt64() } as @Sendable () -> UInt64", { UInt64() } as @Sendable () -> UInt64)
        добавить("Swift.UInt64.init(String)", "UInt64?", "{ UInt64($0) } as @Sendable (String) -> UInt64?", { UInt64($0) } as @Sendable (String) -> UInt64?)
        добавить("Swift.UInt64.init(bigEndian:UInt64)", "UInt64", "{ UInt64(bigEndian: $0) } as @Sendable (UInt64) -> UInt64", { UInt64(bigEndian: $0) } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.init(bitPattern:Int64)", "UInt64", "{ UInt64(bitPattern: $0) } as @Sendable (Int64) -> UInt64", { UInt64(bitPattern: $0) } as @Sendable (Int64) -> UInt64)
        добавить("Swift.UInt64.init(exactly:Double)", "UInt64?", "{ UInt64(exactly: $0) } as @Sendable (Double) -> UInt64?", { UInt64(exactly: $0) } as @Sendable (Double) -> UInt64?)
        добавить("Swift.UInt64.init(exactly:Float)", "UInt64?", "{ UInt64(exactly: $0) } as @Sendable (Float) -> UInt64?", { UInt64(exactly: $0) } as @Sendable (Float) -> UInt64?)
        #if arch(arm64)
        добавить("Swift.UInt64.init(exactly:Float16)", "UInt64?", "{ UInt64(exactly: $0) } as @Sendable (Float16) -> UInt64?", { UInt64(exactly: $0) } as @Sendable (Float16) -> UInt64?)
        #endif
        добавить("Swift.UInt64.init(integerLiteral:UInt64)", "UInt64", "{ UInt64(integerLiteral: $0) } as @Sendable (UInt64) -> UInt64", { UInt64(integerLiteral: $0) } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.init(littleEndian:UInt64)", "UInt64", "{ UInt64(littleEndian: $0) } as @Sendable (UInt64) -> UInt64", { UInt64(littleEndian: $0) } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.isMultiple(UInt64,UInt64)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (UInt64, UInt64) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (UInt64, UInt64) -> Bool)
        добавить("Swift.UInt64.isSigned()", "Bool", "{ UInt64.isSigned } as @Sendable () -> Bool", { UInt64.isSigned } as @Sendable () -> Bool)
        добавить("Swift.UInt64.leadingZeroBitCount(UInt64)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (UInt64) -> Int", { $0.leadingZeroBitCount } as @Sendable (UInt64) -> Int)
        добавить("Swift.UInt64.littleEndian(UInt64)", "UInt64", "{ $0.littleEndian } as @Sendable (UInt64) -> UInt64", { $0.littleEndian } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.magnitude(UInt64)", "UInt64", "{ $0.magnitude } as @Sendable (UInt64) -> UInt64", { $0.magnitude } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.max()", "UInt64", "{ UInt64.max } as @Sendable () -> UInt64", { UInt64.max } as @Sendable () -> UInt64)
        добавить("Swift.UInt64.min()", "UInt64", "{ UInt64.min } as @Sendable () -> UInt64", { UInt64.min } as @Sendable () -> UInt64)
        добавить("Swift.UInt64.nonzeroBitCount(UInt64)", "Int", "{ $0.nonzeroBitCount } as @Sendable (UInt64) -> Int", { $0.nonzeroBitCount } as @Sendable (UInt64) -> Int)
        добавить("Swift.UInt64.signum(UInt64)", "UInt64", "{ $0.signum() } as @Sendable (UInt64) -> UInt64", { $0.signum() } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt64.trailingZeroBitCount(UInt64)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (UInt64) -> Int", { $0.trailingZeroBitCount } as @Sendable (UInt64) -> Int)
        добавить("Swift.UInt64.zero()", "UInt64", "{ UInt64.zero } as @Sendable () -> UInt64", { UInt64.zero } as @Sendable () -> UInt64)
        добавить("Swift.UInt64.|(UInt64,UInt64)", "UInt64", "{ $0 | $1 } as @Sendable (UInt64, UInt64) -> UInt64", { $0 | $1 } as @Sendable (UInt64, UInt64) -> UInt64)
        добавитьИзменение("Swift.UInt64.|=(UInt64,UInt64) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout UInt64, UInt64) -> Void", { $0 |= $1 } as @Sendable (inout UInt64, UInt64) -> Void)
        добавить("Swift.UInt64.~(UInt64)", "UInt64", "{ ~$0 } as @Sendable (UInt64) -> UInt64", { ~$0 } as @Sendable (UInt64) -> UInt64)
        добавить("Swift.UInt8.!=(UInt8,UInt8)", "Bool", "{ $0 != $1 } as @Sendable (UInt8, UInt8) -> Bool", { $0 != $1 } as @Sendable (UInt8, UInt8) -> Bool)
        добавить("Swift.UInt8.%(UInt8,UInt8)", "UInt8", "{ $0 % $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 % $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.%=(UInt8,UInt8) mutating", "Void", "{ $0 %= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 %= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.&(UInt8,UInt8)", "UInt8", "{ $0 & $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 & $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавить("Swift.UInt8.&*(UInt8,UInt8)", "UInt8", "{ $0 &* $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 &* $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.&*=(UInt8,UInt8) mutating", "Void", "{ $0 &*= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 &*= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
    }

    private mutating func часть1056() {
        добавить("Swift.UInt8.&+(UInt8,UInt8)", "UInt8", "{ $0 &+ $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 &+ $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.&+=(UInt8,UInt8) mutating", "Void", "{ $0 &+= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 &+= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.&-(UInt8,UInt8)", "UInt8", "{ $0 &- $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 &- $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.&-=(UInt8,UInt8) mutating", "Void", "{ $0 &-= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 &-= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.&<<(UInt8,UInt8)", "UInt8", "{ $0 &<< $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 &<< $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.&<<=(UInt8,UInt8) mutating", "Void", "{ $0 &<<= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 &<<= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавитьИзменение("Swift.UInt8.&=(UInt8,UInt8) mutating", "Void", "{ $0 &= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 &= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.&>>(UInt8,UInt8)", "UInt8", "{ $0 &>> $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 &>> $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.&>>=(UInt8,UInt8) mutating", "Void", "{ $0 &>>= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 &>>= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.*(UInt8,UInt8)", "UInt8", "{ $0 * $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 * $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.*=(UInt8,UInt8) mutating", "Void", "{ $0 *= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 *= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.+(UInt8)", "UInt8", "{ +$0 } as @Sendable (UInt8) -> UInt8", { +$0 } as @Sendable (UInt8) -> UInt8)
        добавить("Swift.UInt8.+(UInt8,UInt8)", "UInt8", "{ $0 + $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 + $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.+=(UInt8,UInt8) mutating", "Void", "{ $0 += $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 += $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.-(UInt8,UInt8)", "UInt8", "{ $0 - $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 - $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.-=(UInt8,UInt8) mutating", "Void", "{ $0 -= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 -= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8./(UInt8,UInt8)", "UInt8", "{ $0 / $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 / $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8./=(UInt8,UInt8) mutating", "Void", "{ $0 /= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 /= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.<(UInt8,UInt8)", "Bool", "{ $0 < $1 } as @Sendable (UInt8, UInt8) -> Bool", { $0 < $1 } as @Sendable (UInt8, UInt8) -> Bool)
        добавить("Swift.UInt8.<=(UInt8,UInt8)", "Bool", "{ $0 <= $1 } as @Sendable (UInt8, UInt8) -> Bool", { $0 <= $1 } as @Sendable (UInt8, UInt8) -> Bool)
        добавить("Swift.UInt8.==(UInt8,UInt8)", "Bool", "{ $0 == $1 } as @Sendable (UInt8, UInt8) -> Bool", { $0 == $1 } as @Sendable (UInt8, UInt8) -> Bool)
        добавить("Swift.UInt8.>(UInt8,UInt8)", "Bool", "{ $0 > $1 } as @Sendable (UInt8, UInt8) -> Bool", { $0 > $1 } as @Sendable (UInt8, UInt8) -> Bool)
        добавить("Swift.UInt8.>=(UInt8,UInt8)", "Bool", "{ $0 >= $1 } as @Sendable (UInt8, UInt8) -> Bool", { $0 >= $1 } as @Sendable (UInt8, UInt8) -> Bool)
        добавить("Swift.UInt8.^(UInt8,UInt8)", "UInt8", "{ $0 ^ $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 ^ $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.^=(UInt8,UInt8) mutating", "Void", "{ $0 ^= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 ^= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.bigEndian(UInt8)", "UInt8", "{ $0.bigEndian } as @Sendable (UInt8) -> UInt8", { $0.bigEndian } as @Sendable (UInt8) -> UInt8)
        добавить("Swift.UInt8.bitWidth()", "Int", "{ UInt8.bitWidth } as @Sendable () -> Int", { UInt8.bitWidth } as @Sendable () -> Int)
        добавить("Swift.UInt8.bitWidth(UInt8)", "Int", "{ $0.bitWidth } as @Sendable (UInt8) -> Int", { $0.bitWidth } as @Sendable (UInt8) -> Int)
        добавить("Swift.UInt8.byteSwapped(UInt8)", "UInt8", "{ $0.byteSwapped } as @Sendable (UInt8) -> UInt8", { $0.byteSwapped } as @Sendable (UInt8) -> UInt8)
        добавить("Swift.UInt8.description(UInt8)", "String", "{ $0.description } as @Sendable (UInt8) -> String", { $0.description } as @Sendable (UInt8) -> String)
        добавить("Swift.UInt8.init()", "UInt8", "{ UInt8() } as @Sendable () -> UInt8", { UInt8() } as @Sendable () -> UInt8)
        добавить("Swift.UInt8.init(String)", "UInt8?", "{ UInt8($0) } as @Sendable (String) -> UInt8?", { UInt8($0) } as @Sendable (String) -> UInt8?)
        добавить("Swift.UInt8.init(bigEndian:UInt8)", "UInt8", "{ UInt8(bigEndian: $0) } as @Sendable (UInt8) -> UInt8", { UInt8(bigEndian: $0) } as @Sendable (UInt8) -> UInt8)
        добавить("Swift.UInt8.init(bitPattern:Int8)", "UInt8", "{ UInt8(bitPattern: $0) } as @Sendable (Int8) -> UInt8", { UInt8(bitPattern: $0) } as @Sendable (Int8) -> UInt8)
        добавить("Swift.UInt8.init(exactly:Double)", "UInt8?", "{ UInt8(exactly: $0) } as @Sendable (Double) -> UInt8?", { UInt8(exactly: $0) } as @Sendable (Double) -> UInt8?)
        добавить("Swift.UInt8.init(exactly:Float)", "UInt8?", "{ UInt8(exactly: $0) } as @Sendable (Float) -> UInt8?", { UInt8(exactly: $0) } as @Sendable (Float) -> UInt8?)
        #if arch(arm64)
        добавить("Swift.UInt8.init(exactly:Float16)", "UInt8?", "{ UInt8(exactly: $0) } as @Sendable (Float16) -> UInt8?", { UInt8(exactly: $0) } as @Sendable (Float16) -> UInt8?)
        #endif
        добавить("Swift.UInt8.init(integerLiteral:UInt8)", "UInt8", "{ UInt8(integerLiteral: $0) } as @Sendable (UInt8) -> UInt8", { UInt8(integerLiteral: $0) } as @Sendable (UInt8) -> UInt8)
        добавить("Swift.UInt8.init(littleEndian:UInt8)", "UInt8", "{ UInt8(littleEndian: $0) } as @Sendable (UInt8) -> UInt8", { UInt8(littleEndian: $0) } as @Sendable (UInt8) -> UInt8)
        добавить("Swift.UInt8.isMultiple(UInt8,UInt8)", "Bool", "{ $0.isMultiple(of: $1) } as @Sendable (UInt8, UInt8) -> Bool", { $0.isMultiple(of: $1) } as @Sendable (UInt8, UInt8) -> Bool)
        добавить("Swift.UInt8.isSigned()", "Bool", "{ UInt8.isSigned } as @Sendable () -> Bool", { UInt8.isSigned } as @Sendable () -> Bool)
        добавить("Swift.UInt8.leadingZeroBitCount(UInt8)", "Int", "{ $0.leadingZeroBitCount } as @Sendable (UInt8) -> Int", { $0.leadingZeroBitCount } as @Sendable (UInt8) -> Int)
        добавить("Swift.UInt8.littleEndian(UInt8)", "UInt8", "{ $0.littleEndian } as @Sendable (UInt8) -> UInt8", { $0.littleEndian } as @Sendable (UInt8) -> UInt8)
        добавить("Swift.UInt8.magnitude(UInt8)", "UInt8", "{ $0.magnitude } as @Sendable (UInt8) -> UInt8", { $0.magnitude } as @Sendable (UInt8) -> UInt8)
        добавить("Swift.UInt8.max()", "UInt8", "{ UInt8.max } as @Sendable () -> UInt8", { UInt8.max } as @Sendable () -> UInt8)
        добавить("Swift.UInt8.min()", "UInt8", "{ UInt8.min } as @Sendable () -> UInt8", { UInt8.min } as @Sendable () -> UInt8)
        добавить("Swift.UInt8.nonzeroBitCount(UInt8)", "Int", "{ $0.nonzeroBitCount } as @Sendable (UInt8) -> Int", { $0.nonzeroBitCount } as @Sendable (UInt8) -> Int)
        добавить("Swift.UInt8.signum(UInt8)", "UInt8", "{ $0.signum() } as @Sendable (UInt8) -> UInt8", { $0.signum() } as @Sendable (UInt8) -> UInt8)
    }

    private mutating func часть1104() {
        добавить("Swift.UInt8.trailingZeroBitCount(UInt8)", "Int", "{ $0.trailingZeroBitCount } as @Sendable (UInt8) -> Int", { $0.trailingZeroBitCount } as @Sendable (UInt8) -> Int)
        добавить("Swift.UInt8.zero()", "UInt8", "{ UInt8.zero } as @Sendable () -> UInt8", { UInt8.zero } as @Sendable () -> UInt8)
        добавить("Swift.UInt8.|(UInt8,UInt8)", "UInt8", "{ $0 | $1 } as @Sendable (UInt8, UInt8) -> UInt8", { $0 | $1 } as @Sendable (UInt8, UInt8) -> UInt8)
        добавитьИзменение("Swift.UInt8.|=(UInt8,UInt8) mutating", "Void", "{ $0 |= $1 } as @Sendable (inout UInt8, UInt8) -> Void", { $0 |= $1 } as @Sendable (inout UInt8, UInt8) -> Void)
        добавить("Swift.UInt8.~(UInt8)", "UInt8", "{ ~$0 } as @Sendable (UInt8) -> UInt8", { ~$0 } as @Sendable (UInt8) -> UInt8)
        добавить("SwiftUICore.Angle.init(degrees:Double)", "Angle", "{ Angle(degrees: $0) } as @Sendable (Double) -> Angle", { Angle(degrees: $0) } as @Sendable (Double) -> Angle, импорт: "SwiftUI")
        добавить("SwiftUICore.Angle.radians(Angle)", "Double", "{ $0.radians } as @Sendable (Angle) -> Double", { $0.radians } as @Sendable (Angle) -> Double, импорт: "SwiftUI")
        if #available(macOS 15.2, *) {
        добавить("UniformTypeIdentifiers.UTType.png()", "UTType", "{ UTType.png } as @Sendable () -> UTType", { UTType.png } as @Sendable () -> UTType, начинаяСMacOS: "15.2")
        }
        if #available(macOS 15.2, *) {
        добавить("UniformTypeIdentifiers.UTType.utf8PlainText()", "UTType", "{ UTType.utf8PlainText } as @Sendable () -> UTType", { UTType.utf8PlainText } as @Sendable () -> UTType, начинаяСMacOS: "15.2")
        }
        добавить("simd.abs(SIMD2<Double>)", "SIMD2<Double>", "simd.abs as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.abs as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.abs(SIMD2<Float>)", "SIMD2<Float>", "simd.abs as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.abs as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.abs(SIMD2<Int32>)", "SIMD2<Int32>", "simd.abs as @Sendable (SIMD2<Int32>) -> SIMD2<Int32>", simd.abs as @Sendable (SIMD2<Int32>) -> SIMD2<Int32>)
        добавить("simd.abs(SIMD3<Double>)", "SIMD3<Double>", "simd.abs as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.abs as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.abs(SIMD3<Float>)", "SIMD3<Float>", "simd.abs as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.abs as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.abs(SIMD3<Int32>)", "SIMD3<Int32>", "simd.abs as @Sendable (SIMD3<Int32>) -> SIMD3<Int32>", simd.abs as @Sendable (SIMD3<Int32>) -> SIMD3<Int32>)
        добавить("simd.abs(SIMD4<Double>)", "SIMD4<Double>", "simd.abs as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.abs as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.abs(SIMD4<Float>)", "SIMD4<Float>", "simd.abs as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.abs as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.abs(SIMD4<Int32>)", "SIMD4<Int32>", "simd.abs as @Sendable (SIMD4<Int32>) -> SIMD4<Int32>", simd.abs as @Sendable (SIMD4<Int32>) -> SIMD4<Int32>)
        добавить("simd.acos(simd_double2)", "simd_double2", "simd.acos as @Sendable (simd_double2) -> simd_double2", simd.acos as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.acos(simd_double3)", "simd_double3", "simd.acos as @Sendable (simd_double3) -> simd_double3", simd.acos as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.acos(simd_double4)", "simd_double4", "simd.acos as @Sendable (simd_double4) -> simd_double4", simd.acos as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.acos(simd_double8)", "simd_double8", "simd.acos as @Sendable (simd_double8) -> simd_double8", simd.acos as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.acos(simd_float16)", "simd_float16", "simd.acos as @Sendable (simd_float16) -> simd_float16", simd.acos as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.acos(simd_float2)", "simd_float2", "simd.acos as @Sendable (simd_float2) -> simd_float2", simd.acos as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.acos(simd_float3)", "simd_float3", "simd.acos as @Sendable (simd_float3) -> simd_float3", simd.acos as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.acos(simd_float4)", "simd_float4", "simd.acos as @Sendable (simd_float4) -> simd_float4", simd.acos as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.acos(simd_float8)", "simd_float8", "simd.acos as @Sendable (simd_float8) -> simd_float8", simd.acos as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.acosh(simd_double2)", "simd_double2", "simd.acosh as @Sendable (simd_double2) -> simd_double2", simd.acosh as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.acosh(simd_double3)", "simd_double3", "simd.acosh as @Sendable (simd_double3) -> simd_double3", simd.acosh as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.acosh(simd_double4)", "simd_double4", "simd.acosh as @Sendable (simd_double4) -> simd_double4", simd.acosh as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.acosh(simd_double8)", "simd_double8", "simd.acosh as @Sendable (simd_double8) -> simd_double8", simd.acosh as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.acosh(simd_float16)", "simd_float16", "simd.acosh as @Sendable (simd_float16) -> simd_float16", simd.acosh as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.acosh(simd_float2)", "simd_float2", "simd.acosh as @Sendable (simd_float2) -> simd_float2", simd.acosh as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.acosh(simd_float3)", "simd_float3", "simd.acosh as @Sendable (simd_float3) -> simd_float3", simd.acosh as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.acosh(simd_float4)", "simd_float4", "simd.acosh as @Sendable (simd_float4) -> simd_float4", simd.acosh as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.acosh(simd_float8)", "simd_float8", "simd.acosh as @Sendable (simd_float8) -> simd_float8", simd.acosh as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.asin(simd_double2)", "simd_double2", "simd.asin as @Sendable (simd_double2) -> simd_double2", simd.asin as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.asin(simd_double3)", "simd_double3", "simd.asin as @Sendable (simd_double3) -> simd_double3", simd.asin as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.asin(simd_double4)", "simd_double4", "simd.asin as @Sendable (simd_double4) -> simd_double4", simd.asin as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.asin(simd_double8)", "simd_double8", "simd.asin as @Sendable (simd_double8) -> simd_double8", simd.asin as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.asin(simd_float16)", "simd_float16", "simd.asin as @Sendable (simd_float16) -> simd_float16", simd.asin as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.asin(simd_float2)", "simd_float2", "simd.asin as @Sendable (simd_float2) -> simd_float2", simd.asin as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.asin(simd_float3)", "simd_float3", "simd.asin as @Sendable (simd_float3) -> simd_float3", simd.asin as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.asin(simd_float4)", "simd_float4", "simd.asin as @Sendable (simd_float4) -> simd_float4", simd.asin as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.asin(simd_float8)", "simd_float8", "simd.asin as @Sendable (simd_float8) -> simd_float8", simd.asin as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.asinh(simd_double2)", "simd_double2", "simd.asinh as @Sendable (simd_double2) -> simd_double2", simd.asinh as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.asinh(simd_double3)", "simd_double3", "simd.asinh as @Sendable (simd_double3) -> simd_double3", simd.asinh as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.asinh(simd_double4)", "simd_double4", "simd.asinh as @Sendable (simd_double4) -> simd_double4", simd.asinh as @Sendable (simd_double4) -> simd_double4)
    }

    private mutating func часть1152() {
        добавить("simd.asinh(simd_double8)", "simd_double8", "simd.asinh as @Sendable (simd_double8) -> simd_double8", simd.asinh as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.asinh(simd_float16)", "simd_float16", "simd.asinh as @Sendable (simd_float16) -> simd_float16", simd.asinh as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.asinh(simd_float2)", "simd_float2", "simd.asinh as @Sendable (simd_float2) -> simd_float2", simd.asinh as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.asinh(simd_float3)", "simd_float3", "simd.asinh as @Sendable (simd_float3) -> simd_float3", simd.asinh as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.asinh(simd_float4)", "simd_float4", "simd.asinh as @Sendable (simd_float4) -> simd_float4", simd.asinh as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.asinh(simd_float8)", "simd_float8", "simd.asinh as @Sendable (simd_float8) -> simd_float8", simd.asinh as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.atan(simd_double2)", "simd_double2", "simd.atan as @Sendable (simd_double2) -> simd_double2", simd.atan as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.atan(simd_double3)", "simd_double3", "simd.atan as @Sendable (simd_double3) -> simd_double3", simd.atan as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.atan(simd_double4)", "simd_double4", "simd.atan as @Sendable (simd_double4) -> simd_double4", simd.atan as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.atan(simd_double8)", "simd_double8", "simd.atan as @Sendable (simd_double8) -> simd_double8", simd.atan as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.atan(simd_float16)", "simd_float16", "simd.atan as @Sendable (simd_float16) -> simd_float16", simd.atan as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.atan(simd_float2)", "simd_float2", "simd.atan as @Sendable (simd_float2) -> simd_float2", simd.atan as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.atan(simd_float3)", "simd_float3", "simd.atan as @Sendable (simd_float3) -> simd_float3", simd.atan as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.atan(simd_float4)", "simd_float4", "simd.atan as @Sendable (simd_float4) -> simd_float4", simd.atan as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.atan(simd_float8)", "simd_float8", "simd.atan as @Sendable (simd_float8) -> simd_float8", simd.atan as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.atan2(simd_double2,simd_double2)", "simd_double2", "simd.atan2 as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.atan2 as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.atan2(simd_double3,simd_double3)", "simd_double3", "simd.atan2 as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.atan2 as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.atan2(simd_double4,simd_double4)", "simd_double4", "simd.atan2 as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.atan2 as @Sendable (simd_double4, simd_double4) -> simd_double4)
        добавить("simd.atan2(simd_double8,simd_double8)", "simd_double8", "simd.atan2 as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.atan2 as @Sendable (simd_double8, simd_double8) -> simd_double8)
        добавить("simd.atan2(simd_float16,simd_float16)", "simd_float16", "simd.atan2 as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.atan2 as @Sendable (simd_float16, simd_float16) -> simd_float16)
        добавить("simd.atan2(simd_float2,simd_float2)", "simd_float2", "simd.atan2 as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.atan2 as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.atan2(simd_float3,simd_float3)", "simd_float3", "simd.atan2 as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.atan2 as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.atan2(simd_float4,simd_float4)", "simd_float4", "simd.atan2 as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.atan2 as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.atan2(simd_float8,simd_float8)", "simd_float8", "simd.atan2 as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.atan2 as @Sendable (simd_float8, simd_float8) -> simd_float8)
        добавить("simd.atanh(simd_double2)", "simd_double2", "simd.atanh as @Sendable (simd_double2) -> simd_double2", simd.atanh as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.atanh(simd_double3)", "simd_double3", "simd.atanh as @Sendable (simd_double3) -> simd_double3", simd.atanh as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.atanh(simd_double4)", "simd_double4", "simd.atanh as @Sendable (simd_double4) -> simd_double4", simd.atanh as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.atanh(simd_double8)", "simd_double8", "simd.atanh as @Sendable (simd_double8) -> simd_double8", simd.atanh as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.atanh(simd_float16)", "simd_float16", "simd.atanh as @Sendable (simd_float16) -> simd_float16", simd.atanh as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.atanh(simd_float2)", "simd_float2", "simd.atanh as @Sendable (simd_float2) -> simd_float2", simd.atanh as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.atanh(simd_float3)", "simd_float3", "simd.atanh as @Sendable (simd_float3) -> simd_float3", simd.atanh as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.atanh(simd_float4)", "simd_float4", "simd.atanh as @Sendable (simd_float4) -> simd_float4", simd.atanh as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.atanh(simd_float8)", "simd_float8", "simd.atanh as @Sendable (simd_float8) -> simd_float8", simd.atanh as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.cbrt(simd_double2)", "simd_double2", "simd.cbrt as @Sendable (simd_double2) -> simd_double2", simd.cbrt as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.cbrt(simd_double3)", "simd_double3", "simd.cbrt as @Sendable (simd_double3) -> simd_double3", simd.cbrt as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.cbrt(simd_double4)", "simd_double4", "simd.cbrt as @Sendable (simd_double4) -> simd_double4", simd.cbrt as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.cbrt(simd_double8)", "simd_double8", "simd.cbrt as @Sendable (simd_double8) -> simd_double8", simd.cbrt as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.cbrt(simd_float16)", "simd_float16", "simd.cbrt as @Sendable (simd_float16) -> simd_float16", simd.cbrt as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.cbrt(simd_float2)", "simd_float2", "simd.cbrt as @Sendable (simd_float2) -> simd_float2", simd.cbrt as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.cbrt(simd_float3)", "simd_float3", "simd.cbrt as @Sendable (simd_float3) -> simd_float3", simd.cbrt as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.cbrt(simd_float4)", "simd_float4", "simd.cbrt as @Sendable (simd_float4) -> simd_float4", simd.cbrt as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.cbrt(simd_float8)", "simd_float8", "simd.cbrt as @Sendable (simd_float8) -> simd_float8", simd.cbrt as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.ceil(SIMD2<Double>)", "SIMD2<Double>", "simd.ceil as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.ceil as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.ceil(SIMD2<Float>)", "SIMD2<Float>", "simd.ceil as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.ceil as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.ceil(SIMD3<Double>)", "SIMD3<Double>", "simd.ceil as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.ceil as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.ceil(SIMD3<Float>)", "SIMD3<Float>", "simd.ceil as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.ceil as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.ceil(SIMD4<Double>)", "SIMD4<Double>", "simd.ceil as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.ceil as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.ceil(SIMD4<Float>)", "SIMD4<Float>", "simd.ceil as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.ceil as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
    }

    private mutating func часть1200() {
        добавить("simd.clamp(SIMD2<Double>,Double,Double)", "SIMD2<Double>", "simd.clamp as @Sendable (SIMD2<Double>, Double, Double) -> SIMD2<Double>", simd.clamp as @Sendable (SIMD2<Double>, Double, Double) -> SIMD2<Double>)
        добавить("simd.clamp(SIMD2<Double>,SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.clamp as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.clamp as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.clamp(SIMD2<Float>,Float,Float)", "SIMD2<Float>", "simd.clamp as @Sendable (SIMD2<Float>, Float, Float) -> SIMD2<Float>", simd.clamp as @Sendable (SIMD2<Float>, Float, Float) -> SIMD2<Float>)
        добавить("simd.clamp(SIMD2<Float>,SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.clamp as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.clamp as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.clamp(SIMD2<Int32>,Int32,Int32)", "SIMD2<Int32>", "simd.clamp as @Sendable (SIMD2<Int32>, Int32, Int32) -> SIMD2<Int32>", simd.clamp as @Sendable (SIMD2<Int32>, Int32, Int32) -> SIMD2<Int32>)
        добавить("simd.clamp(SIMD2<Int32>,SIMD2<Int32>,SIMD2<Int32>)", "SIMD2<Int32>", "simd.clamp as @Sendable (SIMD2<Int32>, SIMD2<Int32>, SIMD2<Int32>) -> SIMD2<Int32>", simd.clamp as @Sendable (SIMD2<Int32>, SIMD2<Int32>, SIMD2<Int32>) -> SIMD2<Int32>)
        добавить("simd.clamp(SIMD2<UInt32>,SIMD2<UInt32>,SIMD2<UInt32>)", "SIMD2<UInt32>", "simd.clamp as @Sendable (SIMD2<UInt32>, SIMD2<UInt32>, SIMD2<UInt32>) -> SIMD2<UInt32>", simd.clamp as @Sendable (SIMD2<UInt32>, SIMD2<UInt32>, SIMD2<UInt32>) -> SIMD2<UInt32>)
        добавить("simd.clamp(SIMD2<UInt32>,UInt32,UInt32)", "SIMD2<UInt32>", "simd.clamp as @Sendable (SIMD2<UInt32>, UInt32, UInt32) -> SIMD2<UInt32>", simd.clamp as @Sendable (SIMD2<UInt32>, UInt32, UInt32) -> SIMD2<UInt32>)
        добавить("simd.clamp(SIMD3<Double>,Double,Double)", "SIMD3<Double>", "simd.clamp as @Sendable (SIMD3<Double>, Double, Double) -> SIMD3<Double>", simd.clamp as @Sendable (SIMD3<Double>, Double, Double) -> SIMD3<Double>)
        добавить("simd.clamp(SIMD3<Double>,SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.clamp as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.clamp as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.clamp(SIMD3<Float>,Float,Float)", "SIMD3<Float>", "simd.clamp as @Sendable (SIMD3<Float>, Float, Float) -> SIMD3<Float>", simd.clamp as @Sendable (SIMD3<Float>, Float, Float) -> SIMD3<Float>)
        добавить("simd.clamp(SIMD3<Float>,SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.clamp as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.clamp as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.clamp(SIMD3<Int32>,Int32,Int32)", "SIMD3<Int32>", "simd.clamp as @Sendable (SIMD3<Int32>, Int32, Int32) -> SIMD3<Int32>", simd.clamp as @Sendable (SIMD3<Int32>, Int32, Int32) -> SIMD3<Int32>)
        добавить("simd.clamp(SIMD3<Int32>,SIMD3<Int32>,SIMD3<Int32>)", "SIMD3<Int32>", "simd.clamp as @Sendable (SIMD3<Int32>, SIMD3<Int32>, SIMD3<Int32>) -> SIMD3<Int32>", simd.clamp as @Sendable (SIMD3<Int32>, SIMD3<Int32>, SIMD3<Int32>) -> SIMD3<Int32>)
        добавить("simd.clamp(SIMD3<UInt32>,SIMD3<UInt32>,SIMD3<UInt32>)", "SIMD3<UInt32>", "simd.clamp as @Sendable (SIMD3<UInt32>, SIMD3<UInt32>, SIMD3<UInt32>) -> SIMD3<UInt32>", simd.clamp as @Sendable (SIMD3<UInt32>, SIMD3<UInt32>, SIMD3<UInt32>) -> SIMD3<UInt32>)
        добавить("simd.clamp(SIMD3<UInt32>,UInt32,UInt32)", "SIMD3<UInt32>", "simd.clamp as @Sendable (SIMD3<UInt32>, UInt32, UInt32) -> SIMD3<UInt32>", simd.clamp as @Sendable (SIMD3<UInt32>, UInt32, UInt32) -> SIMD3<UInt32>)
        добавить("simd.clamp(SIMD4<Double>,Double,Double)", "SIMD4<Double>", "simd.clamp as @Sendable (SIMD4<Double>, Double, Double) -> SIMD4<Double>", simd.clamp as @Sendable (SIMD4<Double>, Double, Double) -> SIMD4<Double>)
        добавить("simd.clamp(SIMD4<Double>,SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.clamp as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.clamp as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.clamp(SIMD4<Float>,Float,Float)", "SIMD4<Float>", "simd.clamp as @Sendable (SIMD4<Float>, Float, Float) -> SIMD4<Float>", simd.clamp as @Sendable (SIMD4<Float>, Float, Float) -> SIMD4<Float>)
        добавить("simd.clamp(SIMD4<Float>,SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.clamp as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.clamp as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.clamp(SIMD4<Int32>,Int32,Int32)", "SIMD4<Int32>", "simd.clamp as @Sendable (SIMD4<Int32>, Int32, Int32) -> SIMD4<Int32>", simd.clamp as @Sendable (SIMD4<Int32>, Int32, Int32) -> SIMD4<Int32>)
        добавить("simd.clamp(SIMD4<Int32>,SIMD4<Int32>,SIMD4<Int32>)", "SIMD4<Int32>", "simd.clamp as @Sendable (SIMD4<Int32>, SIMD4<Int32>, SIMD4<Int32>) -> SIMD4<Int32>", simd.clamp as @Sendable (SIMD4<Int32>, SIMD4<Int32>, SIMD4<Int32>) -> SIMD4<Int32>)
        добавить("simd.clamp(SIMD4<UInt32>,SIMD4<UInt32>,SIMD4<UInt32>)", "SIMD4<UInt32>", "simd.clamp as @Sendable (SIMD4<UInt32>, SIMD4<UInt32>, SIMD4<UInt32>) -> SIMD4<UInt32>", simd.clamp as @Sendable (SIMD4<UInt32>, SIMD4<UInt32>, SIMD4<UInt32>) -> SIMD4<UInt32>)
        добавить("simd.clamp(SIMD4<UInt32>,UInt32,UInt32)", "SIMD4<UInt32>", "simd.clamp as @Sendable (SIMD4<UInt32>, UInt32, UInt32) -> SIMD4<UInt32>", simd.clamp as @Sendable (SIMD4<UInt32>, UInt32, UInt32) -> SIMD4<UInt32>)
        добавить("simd.cos(simd_double2)", "simd_double2", "simd.cos as @Sendable (simd_double2) -> simd_double2", simd.cos as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.cos(simd_double3)", "simd_double3", "simd.cos as @Sendable (simd_double3) -> simd_double3", simd.cos as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.cos(simd_double4)", "simd_double4", "simd.cos as @Sendable (simd_double4) -> simd_double4", simd.cos as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.cos(simd_double8)", "simd_double8", "simd.cos as @Sendable (simd_double8) -> simd_double8", simd.cos as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.cos(simd_float16)", "simd_float16", "simd.cos as @Sendable (simd_float16) -> simd_float16", simd.cos as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.cos(simd_float2)", "simd_float2", "simd.cos as @Sendable (simd_float2) -> simd_float2", simd.cos as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.cos(simd_float3)", "simd_float3", "simd.cos as @Sendable (simd_float3) -> simd_float3", simd.cos as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.cos(simd_float4)", "simd_float4", "simd.cos as @Sendable (simd_float4) -> simd_float4", simd.cos as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.cos(simd_float8)", "simd_float8", "simd.cos as @Sendable (simd_float8) -> simd_float8", simd.cos as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.cosh(simd_double2)", "simd_double2", "simd.cosh as @Sendable (simd_double2) -> simd_double2", simd.cosh as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.cosh(simd_double3)", "simd_double3", "simd.cosh as @Sendable (simd_double3) -> simd_double3", simd.cosh as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.cosh(simd_double4)", "simd_double4", "simd.cosh as @Sendable (simd_double4) -> simd_double4", simd.cosh as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.cosh(simd_double8)", "simd_double8", "simd.cosh as @Sendable (simd_double8) -> simd_double8", simd.cosh as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.cosh(simd_float16)", "simd_float16", "simd.cosh as @Sendable (simd_float16) -> simd_float16", simd.cosh as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.cosh(simd_float2)", "simd_float2", "simd.cosh as @Sendable (simd_float2) -> simd_float2", simd.cosh as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.cosh(simd_float3)", "simd_float3", "simd.cosh as @Sendable (simd_float3) -> simd_float3", simd.cosh as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.cosh(simd_float4)", "simd_float4", "simd.cosh as @Sendable (simd_float4) -> simd_float4", simd.cosh as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.cosh(simd_float8)", "simd_float8", "simd.cosh as @Sendable (simd_float8) -> simd_float8", simd.cosh as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.cospi(simd_double2)", "simd_double2", "simd.cospi as @Sendable (simd_double2) -> simd_double2", simd.cospi as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.cospi(simd_double3)", "simd_double3", "simd.cospi as @Sendable (simd_double3) -> simd_double3", simd.cospi as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.cospi(simd_double4)", "simd_double4", "simd.cospi as @Sendable (simd_double4) -> simd_double4", simd.cospi as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.cospi(simd_double8)", "simd_double8", "simd.cospi as @Sendable (simd_double8) -> simd_double8", simd.cospi as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.cospi(simd_float16)", "simd_float16", "simd.cospi as @Sendable (simd_float16) -> simd_float16", simd.cospi as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.cospi(simd_float2)", "simd_float2", "simd.cospi as @Sendable (simd_float2) -> simd_float2", simd.cospi as @Sendable (simd_float2) -> simd_float2)
    }

    private mutating func часть1248() {
        добавить("simd.cospi(simd_float3)", "simd_float3", "simd.cospi as @Sendable (simd_float3) -> simd_float3", simd.cospi as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.cospi(simd_float4)", "simd_float4", "simd.cospi as @Sendable (simd_float4) -> simd_float4", simd.cospi as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.cospi(simd_float8)", "simd_float8", "simd.cospi as @Sendable (simd_float8) -> simd_float8", simd.cospi as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.cross(SIMD2<Double>,SIMD2<Double>)", "SIMD3<Double>", "simd.cross as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD3<Double>", simd.cross as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD3<Double>)
        добавить("simd.cross(SIMD2<Float>,SIMD2<Float>)", "SIMD3<Float>", "simd.cross as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD3<Float>", simd.cross as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD3<Float>)
        добавить("simd.cross(SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.cross as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.cross as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.cross(SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.cross as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.cross as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.distance(SIMD2<Double>,SIMD2<Double>)", "Double", "simd.distance as @Sendable (SIMD2<Double>, SIMD2<Double>) -> Double", simd.distance as @Sendable (SIMD2<Double>, SIMD2<Double>) -> Double)
        добавить("simd.distance(SIMD2<Float>,SIMD2<Float>)", "Float", "simd.distance as @Sendable (SIMD2<Float>, SIMD2<Float>) -> Float", simd.distance as @Sendable (SIMD2<Float>, SIMD2<Float>) -> Float)
        добавить("simd.distance(SIMD3<Double>,SIMD3<Double>)", "Double", "simd.distance as @Sendable (SIMD3<Double>, SIMD3<Double>) -> Double", simd.distance as @Sendable (SIMD3<Double>, SIMD3<Double>) -> Double)
        добавить("simd.distance(SIMD3<Float>,SIMD3<Float>)", "Float", "simd.distance as @Sendable (SIMD3<Float>, SIMD3<Float>) -> Float", simd.distance as @Sendable (SIMD3<Float>, SIMD3<Float>) -> Float)
        добавить("simd.distance(SIMD4<Double>,SIMD4<Double>)", "Double", "simd.distance as @Sendable (SIMD4<Double>, SIMD4<Double>) -> Double", simd.distance as @Sendable (SIMD4<Double>, SIMD4<Double>) -> Double)
        добавить("simd.distance(SIMD4<Float>,SIMD4<Float>)", "Float", "simd.distance as @Sendable (SIMD4<Float>, SIMD4<Float>) -> Float", simd.distance as @Sendable (SIMD4<Float>, SIMD4<Float>) -> Float)
        добавить("simd.distance_squared(SIMD2<Double>,SIMD2<Double>)", "Double", "simd.distance_squared as @Sendable (SIMD2<Double>, SIMD2<Double>) -> Double", simd.distance_squared as @Sendable (SIMD2<Double>, SIMD2<Double>) -> Double)
        добавить("simd.distance_squared(SIMD2<Float>,SIMD2<Float>)", "Float", "simd.distance_squared as @Sendable (SIMD2<Float>, SIMD2<Float>) -> Float", simd.distance_squared as @Sendable (SIMD2<Float>, SIMD2<Float>) -> Float)
        добавить("simd.distance_squared(SIMD3<Double>,SIMD3<Double>)", "Double", "simd.distance_squared as @Sendable (SIMD3<Double>, SIMD3<Double>) -> Double", simd.distance_squared as @Sendable (SIMD3<Double>, SIMD3<Double>) -> Double)
        добавить("simd.distance_squared(SIMD3<Float>,SIMD3<Float>)", "Float", "simd.distance_squared as @Sendable (SIMD3<Float>, SIMD3<Float>) -> Float", simd.distance_squared as @Sendable (SIMD3<Float>, SIMD3<Float>) -> Float)
        добавить("simd.distance_squared(SIMD4<Double>,SIMD4<Double>)", "Double", "simd.distance_squared as @Sendable (SIMD4<Double>, SIMD4<Double>) -> Double", simd.distance_squared as @Sendable (SIMD4<Double>, SIMD4<Double>) -> Double)
        добавить("simd.distance_squared(SIMD4<Float>,SIMD4<Float>)", "Float", "simd.distance_squared as @Sendable (SIMD4<Float>, SIMD4<Float>) -> Float", simd.distance_squared as @Sendable (SIMD4<Float>, SIMD4<Float>) -> Float)
        добавить("simd.dot(SIMD2<Double>,SIMD2<Double>)", "Double", "simd.dot as @Sendable (SIMD2<Double>, SIMD2<Double>) -> Double", simd.dot as @Sendable (SIMD2<Double>, SIMD2<Double>) -> Double)
        добавить("simd.dot(SIMD2<Float>,SIMD2<Float>)", "Float", "simd.dot as @Sendable (SIMD2<Float>, SIMD2<Float>) -> Float", simd.dot as @Sendable (SIMD2<Float>, SIMD2<Float>) -> Float)
        добавить("simd.dot(SIMD3<Double>,SIMD3<Double>)", "Double", "simd.dot as @Sendable (SIMD3<Double>, SIMD3<Double>) -> Double", simd.dot as @Sendable (SIMD3<Double>, SIMD3<Double>) -> Double)
        добавить("simd.dot(SIMD3<Float>,SIMD3<Float>)", "Float", "simd.dot as @Sendable (SIMD3<Float>, SIMD3<Float>) -> Float", simd.dot as @Sendable (SIMD3<Float>, SIMD3<Float>) -> Float)
        добавить("simd.dot(SIMD4<Double>,SIMD4<Double>)", "Double", "simd.dot as @Sendable (SIMD4<Double>, SIMD4<Double>) -> Double", simd.dot as @Sendable (SIMD4<Double>, SIMD4<Double>) -> Double)
        добавить("simd.dot(SIMD4<Float>,SIMD4<Float>)", "Float", "simd.dot as @Sendable (SIMD4<Float>, SIMD4<Float>) -> Float", simd.dot as @Sendable (SIMD4<Float>, SIMD4<Float>) -> Float)
        добавить("simd.erf(simd_double2)", "simd_double2", "simd.erf as @Sendable (simd_double2) -> simd_double2", simd.erf as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.erf(simd_double3)", "simd_double3", "simd.erf as @Sendable (simd_double3) -> simd_double3", simd.erf as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.erf(simd_double4)", "simd_double4", "simd.erf as @Sendable (simd_double4) -> simd_double4", simd.erf as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.erf(simd_double8)", "simd_double8", "simd.erf as @Sendable (simd_double8) -> simd_double8", simd.erf as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.erf(simd_float16)", "simd_float16", "simd.erf as @Sendable (simd_float16) -> simd_float16", simd.erf as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.erf(simd_float2)", "simd_float2", "simd.erf as @Sendable (simd_float2) -> simd_float2", simd.erf as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.erf(simd_float3)", "simd_float3", "simd.erf as @Sendable (simd_float3) -> simd_float3", simd.erf as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.erf(simd_float4)", "simd_float4", "simd.erf as @Sendable (simd_float4) -> simd_float4", simd.erf as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.erf(simd_float8)", "simd_float8", "simd.erf as @Sendable (simd_float8) -> simd_float8", simd.erf as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.erfc(simd_double2)", "simd_double2", "simd.erfc as @Sendable (simd_double2) -> simd_double2", simd.erfc as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.erfc(simd_double3)", "simd_double3", "simd.erfc as @Sendable (simd_double3) -> simd_double3", simd.erfc as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.erfc(simd_double4)", "simd_double4", "simd.erfc as @Sendable (simd_double4) -> simd_double4", simd.erfc as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.erfc(simd_double8)", "simd_double8", "simd.erfc as @Sendable (simd_double8) -> simd_double8", simd.erfc as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.erfc(simd_float16)", "simd_float16", "simd.erfc as @Sendable (simd_float16) -> simd_float16", simd.erfc as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.erfc(simd_float2)", "simd_float2", "simd.erfc as @Sendable (simd_float2) -> simd_float2", simd.erfc as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.erfc(simd_float3)", "simd_float3", "simd.erfc as @Sendable (simd_float3) -> simd_float3", simd.erfc as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.erfc(simd_float4)", "simd_float4", "simd.erfc as @Sendable (simd_float4) -> simd_float4", simd.erfc as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.erfc(simd_float8)", "simd_float8", "simd.erfc as @Sendable (simd_float8) -> simd_float8", simd.erfc as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.exp(simd_double2)", "simd_double2", "simd.exp as @Sendable (simd_double2) -> simd_double2", simd.exp as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.exp(simd_double3)", "simd_double3", "simd.exp as @Sendable (simd_double3) -> simd_double3", simd.exp as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.exp(simd_double4)", "simd_double4", "simd.exp as @Sendable (simd_double4) -> simd_double4", simd.exp as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.exp(simd_double8)", "simd_double8", "simd.exp as @Sendable (simd_double8) -> simd_double8", simd.exp as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.exp(simd_float16)", "simd_float16", "simd.exp as @Sendable (simd_float16) -> simd_float16", simd.exp as @Sendable (simd_float16) -> simd_float16)
    }

    private mutating func часть1296() {
        добавить("simd.exp(simd_float2)", "simd_float2", "simd.exp as @Sendable (simd_float2) -> simd_float2", simd.exp as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.exp(simd_float3)", "simd_float3", "simd.exp as @Sendable (simd_float3) -> simd_float3", simd.exp as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.exp(simd_float4)", "simd_float4", "simd.exp as @Sendable (simd_float4) -> simd_float4", simd.exp as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.exp(simd_float8)", "simd_float8", "simd.exp as @Sendable (simd_float8) -> simd_float8", simd.exp as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.exp10(simd_double2)", "simd_double2", "simd.exp10 as @Sendable (simd_double2) -> simd_double2", simd.exp10 as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.exp10(simd_double3)", "simd_double3", "simd.exp10 as @Sendable (simd_double3) -> simd_double3", simd.exp10 as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.exp10(simd_double4)", "simd_double4", "simd.exp10 as @Sendable (simd_double4) -> simd_double4", simd.exp10 as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.exp10(simd_double8)", "simd_double8", "simd.exp10 as @Sendable (simd_double8) -> simd_double8", simd.exp10 as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.exp10(simd_float16)", "simd_float16", "simd.exp10 as @Sendable (simd_float16) -> simd_float16", simd.exp10 as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.exp10(simd_float2)", "simd_float2", "simd.exp10 as @Sendable (simd_float2) -> simd_float2", simd.exp10 as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.exp10(simd_float3)", "simd_float3", "simd.exp10 as @Sendable (simd_float3) -> simd_float3", simd.exp10 as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.exp10(simd_float4)", "simd_float4", "simd.exp10 as @Sendable (simd_float4) -> simd_float4", simd.exp10 as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.exp10(simd_float8)", "simd_float8", "simd.exp10 as @Sendable (simd_float8) -> simd_float8", simd.exp10 as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.exp2(simd_double2)", "simd_double2", "simd.exp2 as @Sendable (simd_double2) -> simd_double2", simd.exp2 as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.exp2(simd_double3)", "simd_double3", "simd.exp2 as @Sendable (simd_double3) -> simd_double3", simd.exp2 as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.exp2(simd_double4)", "simd_double4", "simd.exp2 as @Sendable (simd_double4) -> simd_double4", simd.exp2 as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.exp2(simd_double8)", "simd_double8", "simd.exp2 as @Sendable (simd_double8) -> simd_double8", simd.exp2 as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.exp2(simd_float16)", "simd_float16", "simd.exp2 as @Sendable (simd_float16) -> simd_float16", simd.exp2 as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.exp2(simd_float2)", "simd_float2", "simd.exp2 as @Sendable (simd_float2) -> simd_float2", simd.exp2 as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.exp2(simd_float3)", "simd_float3", "simd.exp2 as @Sendable (simd_float3) -> simd_float3", simd.exp2 as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.exp2(simd_float4)", "simd_float4", "simd.exp2 as @Sendable (simd_float4) -> simd_float4", simd.exp2 as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.exp2(simd_float8)", "simd_float8", "simd.exp2 as @Sendable (simd_float8) -> simd_float8", simd.exp2 as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.expm1(simd_double2)", "simd_double2", "simd.expm1 as @Sendable (simd_double2) -> simd_double2", simd.expm1 as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.expm1(simd_double3)", "simd_double3", "simd.expm1 as @Sendable (simd_double3) -> simd_double3", simd.expm1 as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.expm1(simd_double4)", "simd_double4", "simd.expm1 as @Sendable (simd_double4) -> simd_double4", simd.expm1 as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.expm1(simd_double8)", "simd_double8", "simd.expm1 as @Sendable (simd_double8) -> simd_double8", simd.expm1 as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.expm1(simd_float16)", "simd_float16", "simd.expm1 as @Sendable (simd_float16) -> simd_float16", simd.expm1 as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.expm1(simd_float2)", "simd_float2", "simd.expm1 as @Sendable (simd_float2) -> simd_float2", simd.expm1 as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.expm1(simd_float3)", "simd_float3", "simd.expm1 as @Sendable (simd_float3) -> simd_float3", simd.expm1 as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.expm1(simd_float4)", "simd_float4", "simd.expm1 as @Sendable (simd_float4) -> simd_float4", simd.expm1 as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.expm1(simd_float8)", "simd_float8", "simd.expm1 as @Sendable (simd_float8) -> simd_float8", simd.expm1 as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.floor(SIMD2<Double>)", "SIMD2<Double>", "simd.floor as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.floor as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.floor(SIMD2<Float>)", "SIMD2<Float>", "simd.floor as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.floor as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.floor(SIMD3<Double>)", "SIMD3<Double>", "simd.floor as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.floor as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.floor(SIMD3<Float>)", "SIMD3<Float>", "simd.floor as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.floor as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.floor(SIMD4<Double>)", "SIMD4<Double>", "simd.floor as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.floor as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.floor(SIMD4<Float>)", "SIMD4<Float>", "simd.floor as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.floor as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.fma(simd_double2,simd_double2,simd_double2)", "simd_double2", "simd.fma as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2", simd.fma as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2)
        добавить("simd.fma(simd_double3,simd_double3,simd_double3)", "simd_double3", "simd.fma as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3", simd.fma as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3)
        добавить("simd.fma(simd_double4,simd_double4,simd_double4)", "simd_double4", "simd.fma as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4", simd.fma as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4)
        добавить("simd.fma(simd_double8,simd_double8,simd_double8)", "simd_double8", "simd.fma as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8", simd.fma as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8)
        добавить("simd.fma(simd_float16,simd_float16,simd_float16)", "simd_float16", "simd.fma as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16", simd.fma as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16)
        добавить("simd.fma(simd_float2,simd_float2,simd_float2)", "simd_float2", "simd.fma as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2", simd.fma as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2)
        добавить("simd.fma(simd_float3,simd_float3,simd_float3)", "simd_float3", "simd.fma as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3", simd.fma as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3)
        добавить("simd.fma(simd_float4,simd_float4,simd_float4)", "simd_float4", "simd.fma as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4", simd.fma as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4)
        добавить("simd.fma(simd_float8,simd_float8,simd_float8)", "simd_float8", "simd.fma as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8", simd.fma as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8)
        добавить("simd.fmax(SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.fmax as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.fmax as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.fmax(SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.fmax as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.fmax as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
    }

    private mutating func часть1344() {
        добавить("simd.fmax(SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.fmax as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.fmax as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.fmax(SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.fmax as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.fmax as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.fmax(SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.fmax as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.fmax as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.fmax(SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.fmax as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.fmax as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.fmin(SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.fmin as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.fmin as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.fmin(SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.fmin as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.fmin as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.fmin(SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.fmin as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.fmin as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.fmin(SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.fmin as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.fmin as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.fmin(SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.fmin as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.fmin as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.fmin(SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.fmin as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.fmin as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.fmod(simd_double2,simd_double2)", "simd_double2", "simd.fmod as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.fmod as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.fmod(simd_double3,simd_double3)", "simd_double3", "simd.fmod as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.fmod as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.fmod(simd_double4,simd_double4)", "simd_double4", "simd.fmod as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.fmod as @Sendable (simd_double4, simd_double4) -> simd_double4)
        добавить("simd.fmod(simd_double8,simd_double8)", "simd_double8", "simd.fmod as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.fmod as @Sendable (simd_double8, simd_double8) -> simd_double8)
        добавить("simd.fmod(simd_float16,simd_float16)", "simd_float16", "simd.fmod as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.fmod as @Sendable (simd_float16, simd_float16) -> simd_float16)
        добавить("simd.fmod(simd_float2,simd_float2)", "simd_float2", "simd.fmod as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.fmod as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.fmod(simd_float3,simd_float3)", "simd_float3", "simd.fmod as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.fmod as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.fmod(simd_float4,simd_float4)", "simd_float4", "simd.fmod as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.fmod as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.fmod(simd_float8,simd_float8)", "simd_float8", "simd.fmod as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.fmod as @Sendable (simd_float8, simd_float8) -> simd_float8)
        добавить("simd.fract(SIMD2<Double>)", "SIMD2<Double>", "simd.fract as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.fract as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.fract(SIMD2<Float>)", "SIMD2<Float>", "simd.fract as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.fract as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.fract(SIMD3<Double>)", "SIMD3<Double>", "simd.fract as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.fract as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.fract(SIMD3<Float>)", "SIMD3<Float>", "simd.fract as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.fract as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.fract(SIMD4<Double>)", "SIMD4<Double>", "simd.fract as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.fract as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.fract(SIMD4<Float>)", "SIMD4<Float>", "simd.fract as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.fract as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.hypot(simd_double2,simd_double2)", "simd_double2", "simd.hypot as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.hypot as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.hypot(simd_double3,simd_double3)", "simd_double3", "simd.hypot as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.hypot as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.hypot(simd_double4,simd_double4)", "simd_double4", "simd.hypot as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.hypot as @Sendable (simd_double4, simd_double4) -> simd_double4)
        добавить("simd.hypot(simd_double8,simd_double8)", "simd_double8", "simd.hypot as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.hypot as @Sendable (simd_double8, simd_double8) -> simd_double8)
        добавить("simd.hypot(simd_float16,simd_float16)", "simd_float16", "simd.hypot as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.hypot as @Sendable (simd_float16, simd_float16) -> simd_float16)
        добавить("simd.hypot(simd_float2,simd_float2)", "simd_float2", "simd.hypot as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.hypot as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.hypot(simd_float3,simd_float3)", "simd_float3", "simd.hypot as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.hypot as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.hypot(simd_float4,simd_float4)", "simd_float4", "simd.hypot as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.hypot as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.hypot(simd_float8,simd_float8)", "simd_float8", "simd.hypot as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.hypot as @Sendable (simd_float8, simd_float8) -> simd_float8)
        добавить("simd.isfinite(simd_double2)", "simd_long2", "simd.isfinite as @Sendable (simd_double2) -> simd_long2", simd.isfinite as @Sendable (simd_double2) -> simd_long2)
        добавить("simd.isfinite(simd_double3)", "simd_long3", "simd.isfinite as @Sendable (simd_double3) -> simd_long3", simd.isfinite as @Sendable (simd_double3) -> simd_long3)
        добавить("simd.isfinite(simd_double4)", "simd_long4", "simd.isfinite as @Sendable (simd_double4) -> simd_long4", simd.isfinite as @Sendable (simd_double4) -> simd_long4)
        добавить("simd.isfinite(simd_double8)", "simd_long8", "simd.isfinite as @Sendable (simd_double8) -> simd_long8", simd.isfinite as @Sendable (simd_double8) -> simd_long8)
        добавить("simd.isfinite(simd_float16)", "simd_int16", "simd.isfinite as @Sendable (simd_float16) -> simd_int16", simd.isfinite as @Sendable (simd_float16) -> simd_int16)
        добавить("simd.isfinite(simd_float2)", "simd_int2", "simd.isfinite as @Sendable (simd_float2) -> simd_int2", simd.isfinite as @Sendable (simd_float2) -> simd_int2)
        добавить("simd.isfinite(simd_float3)", "simd_int3", "simd.isfinite as @Sendable (simd_float3) -> simd_int3", simd.isfinite as @Sendable (simd_float3) -> simd_int3)
        добавить("simd.isfinite(simd_float4)", "simd_int4", "simd.isfinite as @Sendable (simd_float4) -> simd_int4", simd.isfinite as @Sendable (simd_float4) -> simd_int4)
        добавить("simd.isfinite(simd_float8)", "simd_int8", "simd.isfinite as @Sendable (simd_float8) -> simd_int8", simd.isfinite as @Sendable (simd_float8) -> simd_int8)
        добавить("simd.isinf(simd_double2)", "simd_long2", "simd.isinf as @Sendable (simd_double2) -> simd_long2", simd.isinf as @Sendable (simd_double2) -> simd_long2)
        добавить("simd.isinf(simd_double3)", "simd_long3", "simd.isinf as @Sendable (simd_double3) -> simd_long3", simd.isinf as @Sendable (simd_double3) -> simd_long3)
        добавить("simd.isinf(simd_double4)", "simd_long4", "simd.isinf as @Sendable (simd_double4) -> simd_long4", simd.isinf as @Sendable (simd_double4) -> simd_long4)
        добавить("simd.isinf(simd_double8)", "simd_long8", "simd.isinf as @Sendable (simd_double8) -> simd_long8", simd.isinf as @Sendable (simd_double8) -> simd_long8)
        добавить("simd.isinf(simd_float16)", "simd_int16", "simd.isinf as @Sendable (simd_float16) -> simd_int16", simd.isinf as @Sendable (simd_float16) -> simd_int16)
    }

    private mutating func часть1392() {
        добавить("simd.isinf(simd_float2)", "simd_int2", "simd.isinf as @Sendable (simd_float2) -> simd_int2", simd.isinf as @Sendable (simd_float2) -> simd_int2)
        добавить("simd.isinf(simd_float3)", "simd_int3", "simd.isinf as @Sendable (simd_float3) -> simd_int3", simd.isinf as @Sendable (simd_float3) -> simd_int3)
        добавить("simd.isinf(simd_float4)", "simd_int4", "simd.isinf as @Sendable (simd_float4) -> simd_int4", simd.isinf as @Sendable (simd_float4) -> simd_int4)
        добавить("simd.isinf(simd_float8)", "simd_int8", "simd.isinf as @Sendable (simd_float8) -> simd_int8", simd.isinf as @Sendable (simd_float8) -> simd_int8)
        добавить("simd.isnan(simd_double2)", "simd_long2", "simd.isnan as @Sendable (simd_double2) -> simd_long2", simd.isnan as @Sendable (simd_double2) -> simd_long2)
        добавить("simd.isnan(simd_double3)", "simd_long3", "simd.isnan as @Sendable (simd_double3) -> simd_long3", simd.isnan as @Sendable (simd_double3) -> simd_long3)
        добавить("simd.isnan(simd_double4)", "simd_long4", "simd.isnan as @Sendable (simd_double4) -> simd_long4", simd.isnan as @Sendable (simd_double4) -> simd_long4)
        добавить("simd.isnan(simd_double8)", "simd_long8", "simd.isnan as @Sendable (simd_double8) -> simd_long8", simd.isnan as @Sendable (simd_double8) -> simd_long8)
        добавить("simd.isnan(simd_float16)", "simd_int16", "simd.isnan as @Sendable (simd_float16) -> simd_int16", simd.isnan as @Sendable (simd_float16) -> simd_int16)
        добавить("simd.isnan(simd_float2)", "simd_int2", "simd.isnan as @Sendable (simd_float2) -> simd_int2", simd.isnan as @Sendable (simd_float2) -> simd_int2)
        добавить("simd.isnan(simd_float3)", "simd_int3", "simd.isnan as @Sendable (simd_float3) -> simd_int3", simd.isnan as @Sendable (simd_float3) -> simd_int3)
        добавить("simd.isnan(simd_float4)", "simd_int4", "simd.isnan as @Sendable (simd_float4) -> simd_int4", simd.isnan as @Sendable (simd_float4) -> simd_int4)
        добавить("simd.isnan(simd_float8)", "simd_int8", "simd.isnan as @Sendable (simd_float8) -> simd_int8", simd.isnan as @Sendable (simd_float8) -> simd_int8)
        добавить("simd.isnormal(simd_double2)", "simd_long2", "simd.isnormal as @Sendable (simd_double2) -> simd_long2", simd.isnormal as @Sendable (simd_double2) -> simd_long2)
        добавить("simd.isnormal(simd_double3)", "simd_long3", "simd.isnormal as @Sendable (simd_double3) -> simd_long3", simd.isnormal as @Sendable (simd_double3) -> simd_long3)
        добавить("simd.isnormal(simd_double4)", "simd_long4", "simd.isnormal as @Sendable (simd_double4) -> simd_long4", simd.isnormal as @Sendable (simd_double4) -> simd_long4)
        добавить("simd.isnormal(simd_double8)", "simd_long8", "simd.isnormal as @Sendable (simd_double8) -> simd_long8", simd.isnormal as @Sendable (simd_double8) -> simd_long8)
        добавить("simd.isnormal(simd_float16)", "simd_int16", "simd.isnormal as @Sendable (simd_float16) -> simd_int16", simd.isnormal as @Sendable (simd_float16) -> simd_int16)
        добавить("simd.isnormal(simd_float2)", "simd_int2", "simd.isnormal as @Sendable (simd_float2) -> simd_int2", simd.isnormal as @Sendable (simd_float2) -> simd_int2)
        добавить("simd.isnormal(simd_float3)", "simd_int3", "simd.isnormal as @Sendable (simd_float3) -> simd_int3", simd.isnormal as @Sendable (simd_float3) -> simd_int3)
        добавить("simd.isnormal(simd_float4)", "simd_int4", "simd.isnormal as @Sendable (simd_float4) -> simd_int4", simd.isnormal as @Sendable (simd_float4) -> simd_int4)
        добавить("simd.isnormal(simd_float8)", "simd_int8", "simd.isnormal as @Sendable (simd_float8) -> simd_int8", simd.isnormal as @Sendable (simd_float8) -> simd_int8)
        добавить("simd.length(SIMD2<Double>)", "Double", "simd.length as @Sendable (SIMD2<Double>) -> Double", simd.length as @Sendable (SIMD2<Double>) -> Double)
        добавить("simd.length(SIMD2<Float>)", "Float", "simd.length as @Sendable (SIMD2<Float>) -> Float", simd.length as @Sendable (SIMD2<Float>) -> Float)
        добавить("simd.length(SIMD3<Double>)", "Double", "simd.length as @Sendable (SIMD3<Double>) -> Double", simd.length as @Sendable (SIMD3<Double>) -> Double)
        добавить("simd.length(SIMD3<Float>)", "Float", "simd.length as @Sendable (SIMD3<Float>) -> Float", simd.length as @Sendable (SIMD3<Float>) -> Float)
        добавить("simd.length(SIMD4<Double>)", "Double", "simd.length as @Sendable (SIMD4<Double>) -> Double", simd.length as @Sendable (SIMD4<Double>) -> Double)
        добавить("simd.length(SIMD4<Float>)", "Float", "simd.length as @Sendable (SIMD4<Float>) -> Float", simd.length as @Sendable (SIMD4<Float>) -> Float)
        добавить("simd.length_squared(SIMD2<Double>)", "Double", "simd.length_squared as @Sendable (SIMD2<Double>) -> Double", simd.length_squared as @Sendable (SIMD2<Double>) -> Double)
        добавить("simd.length_squared(SIMD2<Float>)", "Float", "simd.length_squared as @Sendable (SIMD2<Float>) -> Float", simd.length_squared as @Sendable (SIMD2<Float>) -> Float)
        добавить("simd.length_squared(SIMD3<Double>)", "Double", "simd.length_squared as @Sendable (SIMD3<Double>) -> Double", simd.length_squared as @Sendable (SIMD3<Double>) -> Double)
        добавить("simd.length_squared(SIMD3<Float>)", "Float", "simd.length_squared as @Sendable (SIMD3<Float>) -> Float", simd.length_squared as @Sendable (SIMD3<Float>) -> Float)
        добавить("simd.length_squared(SIMD4<Double>)", "Double", "simd.length_squared as @Sendable (SIMD4<Double>) -> Double", simd.length_squared as @Sendable (SIMD4<Double>) -> Double)
        добавить("simd.length_squared(SIMD4<Float>)", "Float", "simd.length_squared as @Sendable (SIMD4<Float>) -> Float", simd.length_squared as @Sendable (SIMD4<Float>) -> Float)
        добавить("simd.lgamma(simd_double2)", "simd_double2", "simd.lgamma as @Sendable (simd_double2) -> simd_double2", simd.lgamma as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.lgamma(simd_double3)", "simd_double3", "simd.lgamma as @Sendable (simd_double3) -> simd_double3", simd.lgamma as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.lgamma(simd_double4)", "simd_double4", "simd.lgamma as @Sendable (simd_double4) -> simd_double4", simd.lgamma as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.lgamma(simd_double8)", "simd_double8", "simd.lgamma as @Sendable (simd_double8) -> simd_double8", simd.lgamma as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.lgamma(simd_float16)", "simd_float16", "simd.lgamma as @Sendable (simd_float16) -> simd_float16", simd.lgamma as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.lgamma(simd_float2)", "simd_float2", "simd.lgamma as @Sendable (simd_float2) -> simd_float2", simd.lgamma as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.lgamma(simd_float3)", "simd_float3", "simd.lgamma as @Sendable (simd_float3) -> simd_float3", simd.lgamma as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.lgamma(simd_float4)", "simd_float4", "simd.lgamma as @Sendable (simd_float4) -> simd_float4", simd.lgamma as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.lgamma(simd_float8)", "simd_float8", "simd.lgamma as @Sendable (simd_float8) -> simd_float8", simd.lgamma as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.log(simd_double2)", "simd_double2", "simd.log as @Sendable (simd_double2) -> simd_double2", simd.log as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.log(simd_double3)", "simd_double3", "simd.log as @Sendable (simd_double3) -> simd_double3", simd.log as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.log(simd_double4)", "simd_double4", "simd.log as @Sendable (simd_double4) -> simd_double4", simd.log as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.log(simd_double8)", "simd_double8", "simd.log as @Sendable (simd_double8) -> simd_double8", simd.log as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.log(simd_float16)", "simd_float16", "simd.log as @Sendable (simd_float16) -> simd_float16", simd.log as @Sendable (simd_float16) -> simd_float16)
    }

    private mutating func часть1440() {
        добавить("simd.log(simd_float2)", "simd_float2", "simd.log as @Sendable (simd_float2) -> simd_float2", simd.log as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.log(simd_float3)", "simd_float3", "simd.log as @Sendable (simd_float3) -> simd_float3", simd.log as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.log(simd_float4)", "simd_float4", "simd.log as @Sendable (simd_float4) -> simd_float4", simd.log as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.log(simd_float8)", "simd_float8", "simd.log as @Sendable (simd_float8) -> simd_float8", simd.log as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.log10(simd_double2)", "simd_double2", "simd.log10 as @Sendable (simd_double2) -> simd_double2", simd.log10 as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.log10(simd_double3)", "simd_double3", "simd.log10 as @Sendable (simd_double3) -> simd_double3", simd.log10 as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.log10(simd_double4)", "simd_double4", "simd.log10 as @Sendable (simd_double4) -> simd_double4", simd.log10 as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.log10(simd_double8)", "simd_double8", "simd.log10 as @Sendable (simd_double8) -> simd_double8", simd.log10 as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.log10(simd_float16)", "simd_float16", "simd.log10 as @Sendable (simd_float16) -> simd_float16", simd.log10 as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.log10(simd_float2)", "simd_float2", "simd.log10 as @Sendable (simd_float2) -> simd_float2", simd.log10 as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.log10(simd_float3)", "simd_float3", "simd.log10 as @Sendable (simd_float3) -> simd_float3", simd.log10 as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.log10(simd_float4)", "simd_float4", "simd.log10 as @Sendable (simd_float4) -> simd_float4", simd.log10 as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.log10(simd_float8)", "simd_float8", "simd.log10 as @Sendable (simd_float8) -> simd_float8", simd.log10 as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.log1p(simd_double2)", "simd_double2", "simd.log1p as @Sendable (simd_double2) -> simd_double2", simd.log1p as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.log1p(simd_double3)", "simd_double3", "simd.log1p as @Sendable (simd_double3) -> simd_double3", simd.log1p as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.log1p(simd_double4)", "simd_double4", "simd.log1p as @Sendable (simd_double4) -> simd_double4", simd.log1p as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.log1p(simd_double8)", "simd_double8", "simd.log1p as @Sendable (simd_double8) -> simd_double8", simd.log1p as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.log1p(simd_float16)", "simd_float16", "simd.log1p as @Sendable (simd_float16) -> simd_float16", simd.log1p as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.log1p(simd_float2)", "simd_float2", "simd.log1p as @Sendable (simd_float2) -> simd_float2", simd.log1p as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.log1p(simd_float3)", "simd_float3", "simd.log1p as @Sendable (simd_float3) -> simd_float3", simd.log1p as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.log1p(simd_float4)", "simd_float4", "simd.log1p as @Sendable (simd_float4) -> simd_float4", simd.log1p as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.log1p(simd_float8)", "simd_float8", "simd.log1p as @Sendable (simd_float8) -> simd_float8", simd.log1p as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.log2(simd_double2)", "simd_double2", "simd.log2 as @Sendable (simd_double2) -> simd_double2", simd.log2 as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.log2(simd_double3)", "simd_double3", "simd.log2 as @Sendable (simd_double3) -> simd_double3", simd.log2 as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.log2(simd_double4)", "simd_double4", "simd.log2 as @Sendable (simd_double4) -> simd_double4", simd.log2 as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.log2(simd_double8)", "simd_double8", "simd.log2 as @Sendable (simd_double8) -> simd_double8", simd.log2 as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.log2(simd_float16)", "simd_float16", "simd.log2 as @Sendable (simd_float16) -> simd_float16", simd.log2 as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.log2(simd_float2)", "simd_float2", "simd.log2 as @Sendable (simd_float2) -> simd_float2", simd.log2 as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.log2(simd_float3)", "simd_float3", "simd.log2 as @Sendable (simd_float3) -> simd_float3", simd.log2 as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.log2(simd_float4)", "simd_float4", "simd.log2 as @Sendable (simd_float4) -> simd_float4", simd.log2 as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.log2(simd_float8)", "simd_float8", "simd.log2 as @Sendable (simd_float8) -> simd_float8", simd.log2 as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.max(SIMD2<Double>,Double)", "SIMD2<Double>", "simd.max as @Sendable (SIMD2<Double>, Double) -> SIMD2<Double>", simd.max as @Sendable (SIMD2<Double>, Double) -> SIMD2<Double>)
        добавить("simd.max(SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.max as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.max as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.max(SIMD2<Float>,Float)", "SIMD2<Float>", "simd.max as @Sendable (SIMD2<Float>, Float) -> SIMD2<Float>", simd.max as @Sendable (SIMD2<Float>, Float) -> SIMD2<Float>)
        добавить("simd.max(SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.max as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.max as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.max(SIMD2<Int32>,Int32)", "SIMD2<Int32>", "simd.max as @Sendable (SIMD2<Int32>, Int32) -> SIMD2<Int32>", simd.max as @Sendable (SIMD2<Int32>, Int32) -> SIMD2<Int32>)
        добавить("simd.max(SIMD2<Int32>,SIMD2<Int32>)", "SIMD2<Int32>", "simd.max as @Sendable (SIMD2<Int32>, SIMD2<Int32>) -> SIMD2<Int32>", simd.max as @Sendable (SIMD2<Int32>, SIMD2<Int32>) -> SIMD2<Int32>)
        добавить("simd.max(SIMD2<UInt32>,SIMD2<UInt32>)", "SIMD2<UInt32>", "simd.max as @Sendable (SIMD2<UInt32>, SIMD2<UInt32>) -> SIMD2<UInt32>", simd.max as @Sendable (SIMD2<UInt32>, SIMD2<UInt32>) -> SIMD2<UInt32>)
        добавить("simd.max(SIMD2<UInt32>,UInt32)", "SIMD2<UInt32>", "simd.max as @Sendable (SIMD2<UInt32>, UInt32) -> SIMD2<UInt32>", simd.max as @Sendable (SIMD2<UInt32>, UInt32) -> SIMD2<UInt32>)
        добавить("simd.max(SIMD3<Double>,Double)", "SIMD3<Double>", "simd.max as @Sendable (SIMD3<Double>, Double) -> SIMD3<Double>", simd.max as @Sendable (SIMD3<Double>, Double) -> SIMD3<Double>)
        добавить("simd.max(SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.max as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.max as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.max(SIMD3<Float>,Float)", "SIMD3<Float>", "simd.max as @Sendable (SIMD3<Float>, Float) -> SIMD3<Float>", simd.max as @Sendable (SIMD3<Float>, Float) -> SIMD3<Float>)
        добавить("simd.max(SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.max as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.max as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.max(SIMD3<Int32>,Int32)", "SIMD3<Int32>", "simd.max as @Sendable (SIMD3<Int32>, Int32) -> SIMD3<Int32>", simd.max as @Sendable (SIMD3<Int32>, Int32) -> SIMD3<Int32>)
        добавить("simd.max(SIMD3<Int32>,SIMD3<Int32>)", "SIMD3<Int32>", "simd.max as @Sendable (SIMD3<Int32>, SIMD3<Int32>) -> SIMD3<Int32>", simd.max as @Sendable (SIMD3<Int32>, SIMD3<Int32>) -> SIMD3<Int32>)
        добавить("simd.max(SIMD3<UInt32>,SIMD3<UInt32>)", "SIMD3<UInt32>", "simd.max as @Sendable (SIMD3<UInt32>, SIMD3<UInt32>) -> SIMD3<UInt32>", simd.max as @Sendable (SIMD3<UInt32>, SIMD3<UInt32>) -> SIMD3<UInt32>)
        добавить("simd.max(SIMD3<UInt32>,UInt32)", "SIMD3<UInt32>", "simd.max as @Sendable (SIMD3<UInt32>, UInt32) -> SIMD3<UInt32>", simd.max as @Sendable (SIMD3<UInt32>, UInt32) -> SIMD3<UInt32>)
        добавить("simd.max(SIMD4<Double>,Double)", "SIMD4<Double>", "simd.max as @Sendable (SIMD4<Double>, Double) -> SIMD4<Double>", simd.max as @Sendable (SIMD4<Double>, Double) -> SIMD4<Double>)
    }

    private mutating func часть1488() {
        добавить("simd.max(SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.max as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.max as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.max(SIMD4<Float>,Float)", "SIMD4<Float>", "simd.max as @Sendable (SIMD4<Float>, Float) -> SIMD4<Float>", simd.max as @Sendable (SIMD4<Float>, Float) -> SIMD4<Float>)
        добавить("simd.max(SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.max as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.max as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.max(SIMD4<Int32>,Int32)", "SIMD4<Int32>", "simd.max as @Sendable (SIMD4<Int32>, Int32) -> SIMD4<Int32>", simd.max as @Sendable (SIMD4<Int32>, Int32) -> SIMD4<Int32>)
        добавить("simd.max(SIMD4<Int32>,SIMD4<Int32>)", "SIMD4<Int32>", "simd.max as @Sendable (SIMD4<Int32>, SIMD4<Int32>) -> SIMD4<Int32>", simd.max as @Sendable (SIMD4<Int32>, SIMD4<Int32>) -> SIMD4<Int32>)
        добавить("simd.max(SIMD4<UInt32>,SIMD4<UInt32>)", "SIMD4<UInt32>", "simd.max as @Sendable (SIMD4<UInt32>, SIMD4<UInt32>) -> SIMD4<UInt32>", simd.max as @Sendable (SIMD4<UInt32>, SIMD4<UInt32>) -> SIMD4<UInt32>)
        добавить("simd.max(SIMD4<UInt32>,UInt32)", "SIMD4<UInt32>", "simd.max as @Sendable (SIMD4<UInt32>, UInt32) -> SIMD4<UInt32>", simd.max as @Sendable (SIMD4<UInt32>, UInt32) -> SIMD4<UInt32>)
        добавить("simd.min(SIMD2<Double>,Double)", "SIMD2<Double>", "simd.min as @Sendable (SIMD2<Double>, Double) -> SIMD2<Double>", simd.min as @Sendable (SIMD2<Double>, Double) -> SIMD2<Double>)
        добавить("simd.min(SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.min as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.min as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.min(SIMD2<Float>,Float)", "SIMD2<Float>", "simd.min as @Sendable (SIMD2<Float>, Float) -> SIMD2<Float>", simd.min as @Sendable (SIMD2<Float>, Float) -> SIMD2<Float>)
        добавить("simd.min(SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.min as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.min as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.min(SIMD2<Int32>,Int32)", "SIMD2<Int32>", "simd.min as @Sendable (SIMD2<Int32>, Int32) -> SIMD2<Int32>", simd.min as @Sendable (SIMD2<Int32>, Int32) -> SIMD2<Int32>)
        добавить("simd.min(SIMD2<Int32>,SIMD2<Int32>)", "SIMD2<Int32>", "simd.min as @Sendable (SIMD2<Int32>, SIMD2<Int32>) -> SIMD2<Int32>", simd.min as @Sendable (SIMD2<Int32>, SIMD2<Int32>) -> SIMD2<Int32>)
        добавить("simd.min(SIMD2<UInt32>,SIMD2<UInt32>)", "SIMD2<UInt32>", "simd.min as @Sendable (SIMD2<UInt32>, SIMD2<UInt32>) -> SIMD2<UInt32>", simd.min as @Sendable (SIMD2<UInt32>, SIMD2<UInt32>) -> SIMD2<UInt32>)
        добавить("simd.min(SIMD2<UInt32>,UInt32)", "SIMD2<UInt32>", "simd.min as @Sendable (SIMD2<UInt32>, UInt32) -> SIMD2<UInt32>", simd.min as @Sendable (SIMD2<UInt32>, UInt32) -> SIMD2<UInt32>)
        добавить("simd.min(SIMD3<Double>,Double)", "SIMD3<Double>", "simd.min as @Sendable (SIMD3<Double>, Double) -> SIMD3<Double>", simd.min as @Sendable (SIMD3<Double>, Double) -> SIMD3<Double>)
        добавить("simd.min(SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.min as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.min as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.min(SIMD3<Float>,Float)", "SIMD3<Float>", "simd.min as @Sendable (SIMD3<Float>, Float) -> SIMD3<Float>", simd.min as @Sendable (SIMD3<Float>, Float) -> SIMD3<Float>)
        добавить("simd.min(SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.min as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.min as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.min(SIMD3<Int32>,Int32)", "SIMD3<Int32>", "simd.min as @Sendable (SIMD3<Int32>, Int32) -> SIMD3<Int32>", simd.min as @Sendable (SIMD3<Int32>, Int32) -> SIMD3<Int32>)
        добавить("simd.min(SIMD3<Int32>,SIMD3<Int32>)", "SIMD3<Int32>", "simd.min as @Sendable (SIMD3<Int32>, SIMD3<Int32>) -> SIMD3<Int32>", simd.min as @Sendable (SIMD3<Int32>, SIMD3<Int32>) -> SIMD3<Int32>)
        добавить("simd.min(SIMD3<UInt32>,SIMD3<UInt32>)", "SIMD3<UInt32>", "simd.min as @Sendable (SIMD3<UInt32>, SIMD3<UInt32>) -> SIMD3<UInt32>", simd.min as @Sendable (SIMD3<UInt32>, SIMD3<UInt32>) -> SIMD3<UInt32>)
        добавить("simd.min(SIMD3<UInt32>,UInt32)", "SIMD3<UInt32>", "simd.min as @Sendable (SIMD3<UInt32>, UInt32) -> SIMD3<UInt32>", simd.min as @Sendable (SIMD3<UInt32>, UInt32) -> SIMD3<UInt32>)
        добавить("simd.min(SIMD4<Double>,Double)", "SIMD4<Double>", "simd.min as @Sendable (SIMD4<Double>, Double) -> SIMD4<Double>", simd.min as @Sendable (SIMD4<Double>, Double) -> SIMD4<Double>)
        добавить("simd.min(SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.min as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.min as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.min(SIMD4<Float>,Float)", "SIMD4<Float>", "simd.min as @Sendable (SIMD4<Float>, Float) -> SIMD4<Float>", simd.min as @Sendable (SIMD4<Float>, Float) -> SIMD4<Float>)
        добавить("simd.min(SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.min as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.min as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.min(SIMD4<Int32>,Int32)", "SIMD4<Int32>", "simd.min as @Sendable (SIMD4<Int32>, Int32) -> SIMD4<Int32>", simd.min as @Sendable (SIMD4<Int32>, Int32) -> SIMD4<Int32>)
        добавить("simd.min(SIMD4<Int32>,SIMD4<Int32>)", "SIMD4<Int32>", "simd.min as @Sendable (SIMD4<Int32>, SIMD4<Int32>) -> SIMD4<Int32>", simd.min as @Sendable (SIMD4<Int32>, SIMD4<Int32>) -> SIMD4<Int32>)
        добавить("simd.min(SIMD4<UInt32>,SIMD4<UInt32>)", "SIMD4<UInt32>", "simd.min as @Sendable (SIMD4<UInt32>, SIMD4<UInt32>) -> SIMD4<UInt32>", simd.min as @Sendable (SIMD4<UInt32>, SIMD4<UInt32>) -> SIMD4<UInt32>)
        добавить("simd.min(SIMD4<UInt32>,UInt32)", "SIMD4<UInt32>", "simd.min as @Sendable (SIMD4<UInt32>, UInt32) -> SIMD4<UInt32>", simd.min as @Sendable (SIMD4<UInt32>, UInt32) -> SIMD4<UInt32>)
        добавить("simd.mix(SIMD2<Double>,SIMD2<Double>,Double)", "SIMD2<Double>", "simd.mix as @Sendable (SIMD2<Double>, SIMD2<Double>, Double) -> SIMD2<Double>", simd.mix as @Sendable (SIMD2<Double>, SIMD2<Double>, Double) -> SIMD2<Double>)
        добавить("simd.mix(SIMD2<Double>,SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.mix as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.mix as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.mix(SIMD2<Float>,SIMD2<Float>,Float)", "SIMD2<Float>", "simd.mix as @Sendable (SIMD2<Float>, SIMD2<Float>, Float) -> SIMD2<Float>", simd.mix as @Sendable (SIMD2<Float>, SIMD2<Float>, Float) -> SIMD2<Float>)
        добавить("simd.mix(SIMD2<Float>,SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.mix as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.mix as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.mix(SIMD3<Double>,SIMD3<Double>,Double)", "SIMD3<Double>", "simd.mix as @Sendable (SIMD3<Double>, SIMD3<Double>, Double) -> SIMD3<Double>", simd.mix as @Sendable (SIMD3<Double>, SIMD3<Double>, Double) -> SIMD3<Double>)
        добавить("simd.mix(SIMD3<Double>,SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.mix as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.mix as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.mix(SIMD3<Float>,SIMD3<Float>,Float)", "SIMD3<Float>", "simd.mix as @Sendable (SIMD3<Float>, SIMD3<Float>, Float) -> SIMD3<Float>", simd.mix as @Sendable (SIMD3<Float>, SIMD3<Float>, Float) -> SIMD3<Float>)
        добавить("simd.mix(SIMD3<Float>,SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.mix as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.mix as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.mix(SIMD4<Double>,SIMD4<Double>,Double)", "SIMD4<Double>", "simd.mix as @Sendable (SIMD4<Double>, SIMD4<Double>, Double) -> SIMD4<Double>", simd.mix as @Sendable (SIMD4<Double>, SIMD4<Double>, Double) -> SIMD4<Double>)
        добавить("simd.mix(SIMD4<Double>,SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.mix as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.mix as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.mix(SIMD4<Float>,SIMD4<Float>,Float)", "SIMD4<Float>", "simd.mix as @Sendable (SIMD4<Float>, SIMD4<Float>, Float) -> SIMD4<Float>", simd.mix as @Sendable (SIMD4<Float>, SIMD4<Float>, Float) -> SIMD4<Float>)
        добавить("simd.mix(SIMD4<Float>,SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.mix as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.mix as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.nextafter(simd_double2,simd_double2)", "simd_double2", "simd.nextafter as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.nextafter as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.nextafter(simd_double3,simd_double3)", "simd_double3", "simd.nextafter as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.nextafter as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.nextafter(simd_double4,simd_double4)", "simd_double4", "simd.nextafter as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.nextafter as @Sendable (simd_double4, simd_double4) -> simd_double4)
        добавить("simd.nextafter(simd_double8,simd_double8)", "simd_double8", "simd.nextafter as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.nextafter as @Sendable (simd_double8, simd_double8) -> simd_double8)
        добавить("simd.nextafter(simd_float16,simd_float16)", "simd_float16", "simd.nextafter as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.nextafter as @Sendable (simd_float16, simd_float16) -> simd_float16)
    }

    private mutating func часть1536() {
        добавить("simd.nextafter(simd_float2,simd_float2)", "simd_float2", "simd.nextafter as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.nextafter as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.nextafter(simd_float3,simd_float3)", "simd_float3", "simd.nextafter as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.nextafter as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.nextafter(simd_float4,simd_float4)", "simd_float4", "simd.nextafter as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.nextafter as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.nextafter(simd_float8,simd_float8)", "simd_float8", "simd.nextafter as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.nextafter as @Sendable (simd_float8, simd_float8) -> simd_float8)
        добавить("simd.norm_inf(SIMD2<Double>)", "Double", "simd.norm_inf as @Sendable (SIMD2<Double>) -> Double", simd.norm_inf as @Sendable (SIMD2<Double>) -> Double)
        добавить("simd.norm_inf(SIMD2<Float>)", "Float", "simd.norm_inf as @Sendable (SIMD2<Float>) -> Float", simd.norm_inf as @Sendable (SIMD2<Float>) -> Float)
        добавить("simd.norm_inf(SIMD3<Double>)", "Double", "simd.norm_inf as @Sendable (SIMD3<Double>) -> Double", simd.norm_inf as @Sendable (SIMD3<Double>) -> Double)
        добавить("simd.norm_inf(SIMD3<Float>)", "Float", "simd.norm_inf as @Sendable (SIMD3<Float>) -> Float", simd.norm_inf as @Sendable (SIMD3<Float>) -> Float)
        добавить("simd.norm_inf(SIMD4<Double>)", "Double", "simd.norm_inf as @Sendable (SIMD4<Double>) -> Double", simd.norm_inf as @Sendable (SIMD4<Double>) -> Double)
        добавить("simd.norm_inf(SIMD4<Float>)", "Float", "simd.norm_inf as @Sendable (SIMD4<Float>) -> Float", simd.norm_inf as @Sendable (SIMD4<Float>) -> Float)
        добавить("simd.norm_one(SIMD2<Double>)", "Double", "simd.norm_one as @Sendable (SIMD2<Double>) -> Double", simd.norm_one as @Sendable (SIMD2<Double>) -> Double)
        добавить("simd.norm_one(SIMD2<Float>)", "Float", "simd.norm_one as @Sendable (SIMD2<Float>) -> Float", simd.norm_one as @Sendable (SIMD2<Float>) -> Float)
        добавить("simd.norm_one(SIMD3<Double>)", "Double", "simd.norm_one as @Sendable (SIMD3<Double>) -> Double", simd.norm_one as @Sendable (SIMD3<Double>) -> Double)
        добавить("simd.norm_one(SIMD3<Float>)", "Float", "simd.norm_one as @Sendable (SIMD3<Float>) -> Float", simd.norm_one as @Sendable (SIMD3<Float>) -> Float)
        добавить("simd.norm_one(SIMD4<Double>)", "Double", "simd.norm_one as @Sendable (SIMD4<Double>) -> Double", simd.norm_one as @Sendable (SIMD4<Double>) -> Double)
        добавить("simd.norm_one(SIMD4<Float>)", "Float", "simd.norm_one as @Sendable (SIMD4<Float>) -> Float", simd.norm_one as @Sendable (SIMD4<Float>) -> Float)
        добавить("simd.normalize(SIMD2<Double>)", "SIMD2<Double>", "simd.normalize as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.normalize as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.normalize(SIMD2<Float>)", "SIMD2<Float>", "simd.normalize as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.normalize as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.normalize(SIMD3<Double>)", "SIMD3<Double>", "simd.normalize as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.normalize as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.normalize(SIMD3<Float>)", "SIMD3<Float>", "simd.normalize as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.normalize as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.normalize(SIMD4<Double>)", "SIMD4<Double>", "simd.normalize as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.normalize as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.normalize(SIMD4<Float>)", "SIMD4<Float>", "simd.normalize as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.normalize as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.pow(simd_double2,simd_double2)", "simd_double2", "simd.pow as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.pow as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.pow(simd_double3,simd_double3)", "simd_double3", "simd.pow as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.pow as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.pow(simd_double4,simd_double4)", "simd_double4", "simd.pow as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.pow as @Sendable (simd_double4, simd_double4) -> simd_double4)
        добавить("simd.pow(simd_double8,simd_double8)", "simd_double8", "simd.pow as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.pow as @Sendable (simd_double8, simd_double8) -> simd_double8)
        добавить("simd.pow(simd_float16,simd_float16)", "simd_float16", "simd.pow as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.pow as @Sendable (simd_float16, simd_float16) -> simd_float16)
        добавить("simd.pow(simd_float2,simd_float2)", "simd_float2", "simd.pow as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.pow as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.pow(simd_float3,simd_float3)", "simd_float3", "simd.pow as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.pow as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.pow(simd_float4,simd_float4)", "simd_float4", "simd.pow as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.pow as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.pow(simd_float8,simd_float8)", "simd_float8", "simd.pow as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.pow as @Sendable (simd_float8, simd_float8) -> simd_float8)
        добавить("simd.project(SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.project as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.project as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.project(SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.project as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.project as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.project(SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.project as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.project as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.project(SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.project as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.project as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.project(SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.project as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.project as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.project(SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.project as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.project as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.recip(Double)", "Double", "simd.recip as @Sendable (Double) -> Double", simd.recip as @Sendable (Double) -> Double)
        добавить("simd.recip(Float)", "Float", "simd.recip as @Sendable (Float) -> Float", simd.recip as @Sendable (Float) -> Float)
        добавить("simd.recip(SIMD2<Double>)", "SIMD2<Double>", "simd.recip as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.recip as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.recip(SIMD2<Float>)", "SIMD2<Float>", "simd.recip as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.recip as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.recip(SIMD3<Double>)", "SIMD3<Double>", "simd.recip as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.recip as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.recip(SIMD3<Float>)", "SIMD3<Float>", "simd.recip as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.recip as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.recip(SIMD4<Double>)", "SIMD4<Double>", "simd.recip as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.recip as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.recip(SIMD4<Float>)", "SIMD4<Float>", "simd.recip as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.recip as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.reduce_add(SIMD2<Double>)", "Double", "simd.reduce_add as @Sendable (SIMD2<Double>) -> Double", simd.reduce_add as @Sendable (SIMD2<Double>) -> Double)
        добавить("simd.reduce_add(SIMD2<Float>)", "Float", "simd.reduce_add as @Sendable (SIMD2<Float>) -> Float", simd.reduce_add as @Sendable (SIMD2<Float>) -> Float)
        добавить("simd.reduce_add(SIMD2<Int32>)", "Int32", "simd.reduce_add as @Sendable (SIMD2<Int32>) -> Int32", simd.reduce_add as @Sendable (SIMD2<Int32>) -> Int32)
    }

    private mutating func часть1584() {
        добавить("simd.reduce_add(SIMD2<UInt32>)", "UInt32", "simd.reduce_add as @Sendable (SIMD2<UInt32>) -> UInt32", simd.reduce_add as @Sendable (SIMD2<UInt32>) -> UInt32)
        добавить("simd.reduce_add(SIMD3<Double>)", "Double", "simd.reduce_add as @Sendable (SIMD3<Double>) -> Double", simd.reduce_add as @Sendable (SIMD3<Double>) -> Double)
        добавить("simd.reduce_add(SIMD3<Float>)", "Float", "simd.reduce_add as @Sendable (SIMD3<Float>) -> Float", simd.reduce_add as @Sendable (SIMD3<Float>) -> Float)
        добавить("simd.reduce_add(SIMD3<Int32>)", "Int32", "simd.reduce_add as @Sendable (SIMD3<Int32>) -> Int32", simd.reduce_add as @Sendable (SIMD3<Int32>) -> Int32)
        добавить("simd.reduce_add(SIMD3<UInt32>)", "UInt32", "simd.reduce_add as @Sendable (SIMD3<UInt32>) -> UInt32", simd.reduce_add as @Sendable (SIMD3<UInt32>) -> UInt32)
        добавить("simd.reduce_add(SIMD4<Double>)", "Double", "simd.reduce_add as @Sendable (SIMD4<Double>) -> Double", simd.reduce_add as @Sendable (SIMD4<Double>) -> Double)
        добавить("simd.reduce_add(SIMD4<Float>)", "Float", "simd.reduce_add as @Sendable (SIMD4<Float>) -> Float", simd.reduce_add as @Sendable (SIMD4<Float>) -> Float)
        добавить("simd.reduce_add(SIMD4<Int32>)", "Int32", "simd.reduce_add as @Sendable (SIMD4<Int32>) -> Int32", simd.reduce_add as @Sendable (SIMD4<Int32>) -> Int32)
        добавить("simd.reduce_add(SIMD4<UInt32>)", "UInt32", "simd.reduce_add as @Sendable (SIMD4<UInt32>) -> UInt32", simd.reduce_add as @Sendable (SIMD4<UInt32>) -> UInt32)
        добавить("simd.reduce_max(SIMD2<Double>)", "Double", "simd.reduce_max as @Sendable (SIMD2<Double>) -> Double", simd.reduce_max as @Sendable (SIMD2<Double>) -> Double)
        добавить("simd.reduce_max(SIMD2<Float>)", "Float", "simd.reduce_max as @Sendable (SIMD2<Float>) -> Float", simd.reduce_max as @Sendable (SIMD2<Float>) -> Float)
        добавить("simd.reduce_max(SIMD2<Int32>)", "Int32", "simd.reduce_max as @Sendable (SIMD2<Int32>) -> Int32", simd.reduce_max as @Sendable (SIMD2<Int32>) -> Int32)
        добавить("simd.reduce_max(SIMD2<UInt32>)", "UInt32", "simd.reduce_max as @Sendable (SIMD2<UInt32>) -> UInt32", simd.reduce_max as @Sendable (SIMD2<UInt32>) -> UInt32)
        добавить("simd.reduce_max(SIMD3<Double>)", "Double", "simd.reduce_max as @Sendable (SIMD3<Double>) -> Double", simd.reduce_max as @Sendable (SIMD3<Double>) -> Double)
        добавить("simd.reduce_max(SIMD3<Float>)", "Float", "simd.reduce_max as @Sendable (SIMD3<Float>) -> Float", simd.reduce_max as @Sendable (SIMD3<Float>) -> Float)
        добавить("simd.reduce_max(SIMD3<Int32>)", "Int32", "simd.reduce_max as @Sendable (SIMD3<Int32>) -> Int32", simd.reduce_max as @Sendable (SIMD3<Int32>) -> Int32)
        добавить("simd.reduce_max(SIMD3<UInt32>)", "UInt32", "simd.reduce_max as @Sendable (SIMD3<UInt32>) -> UInt32", simd.reduce_max as @Sendable (SIMD3<UInt32>) -> UInt32)
        добавить("simd.reduce_max(SIMD4<Double>)", "Double", "simd.reduce_max as @Sendable (SIMD4<Double>) -> Double", simd.reduce_max as @Sendable (SIMD4<Double>) -> Double)
        добавить("simd.reduce_max(SIMD4<Float>)", "Float", "simd.reduce_max as @Sendable (SIMD4<Float>) -> Float", simd.reduce_max as @Sendable (SIMD4<Float>) -> Float)
        добавить("simd.reduce_max(SIMD4<Int32>)", "Int32", "simd.reduce_max as @Sendable (SIMD4<Int32>) -> Int32", simd.reduce_max as @Sendable (SIMD4<Int32>) -> Int32)
        добавить("simd.reduce_max(SIMD4<UInt32>)", "UInt32", "simd.reduce_max as @Sendable (SIMD4<UInt32>) -> UInt32", simd.reduce_max as @Sendable (SIMD4<UInt32>) -> UInt32)
        добавить("simd.reduce_min(SIMD2<Double>)", "Double", "simd.reduce_min as @Sendable (SIMD2<Double>) -> Double", simd.reduce_min as @Sendable (SIMD2<Double>) -> Double)
        добавить("simd.reduce_min(SIMD2<Float>)", "Float", "simd.reduce_min as @Sendable (SIMD2<Float>) -> Float", simd.reduce_min as @Sendable (SIMD2<Float>) -> Float)
        добавить("simd.reduce_min(SIMD2<Int32>)", "Int32", "simd.reduce_min as @Sendable (SIMD2<Int32>) -> Int32", simd.reduce_min as @Sendable (SIMD2<Int32>) -> Int32)
        добавить("simd.reduce_min(SIMD2<UInt32>)", "UInt32", "simd.reduce_min as @Sendable (SIMD2<UInt32>) -> UInt32", simd.reduce_min as @Sendable (SIMD2<UInt32>) -> UInt32)
        добавить("simd.reduce_min(SIMD3<Double>)", "Double", "simd.reduce_min as @Sendable (SIMD3<Double>) -> Double", simd.reduce_min as @Sendable (SIMD3<Double>) -> Double)
        добавить("simd.reduce_min(SIMD3<Float>)", "Float", "simd.reduce_min as @Sendable (SIMD3<Float>) -> Float", simd.reduce_min as @Sendable (SIMD3<Float>) -> Float)
        добавить("simd.reduce_min(SIMD3<Int32>)", "Int32", "simd.reduce_min as @Sendable (SIMD3<Int32>) -> Int32", simd.reduce_min as @Sendable (SIMD3<Int32>) -> Int32)
        добавить("simd.reduce_min(SIMD3<UInt32>)", "UInt32", "simd.reduce_min as @Sendable (SIMD3<UInt32>) -> UInt32", simd.reduce_min as @Sendable (SIMD3<UInt32>) -> UInt32)
        добавить("simd.reduce_min(SIMD4<Double>)", "Double", "simd.reduce_min as @Sendable (SIMD4<Double>) -> Double", simd.reduce_min as @Sendable (SIMD4<Double>) -> Double)
        добавить("simd.reduce_min(SIMD4<Float>)", "Float", "simd.reduce_min as @Sendable (SIMD4<Float>) -> Float", simd.reduce_min as @Sendable (SIMD4<Float>) -> Float)
        добавить("simd.reduce_min(SIMD4<Int32>)", "Int32", "simd.reduce_min as @Sendable (SIMD4<Int32>) -> Int32", simd.reduce_min as @Sendable (SIMD4<Int32>) -> Int32)
        добавить("simd.reduce_min(SIMD4<UInt32>)", "UInt32", "simd.reduce_min as @Sendable (SIMD4<UInt32>) -> UInt32", simd.reduce_min as @Sendable (SIMD4<UInt32>) -> UInt32)
        добавить("simd.reflect(SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.reflect as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.reflect as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.reflect(SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.reflect as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.reflect as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.reflect(SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.reflect as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.reflect as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.reflect(SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.reflect as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.reflect as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.reflect(SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.reflect as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.reflect as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.reflect(SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.reflect as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.reflect as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.refract(SIMD2<Double>,SIMD2<Double>,Double)", "SIMD2<Double>", "simd.refract as @Sendable (SIMD2<Double>, SIMD2<Double>, Double) -> SIMD2<Double>", simd.refract as @Sendable (SIMD2<Double>, SIMD2<Double>, Double) -> SIMD2<Double>)
        добавить("simd.refract(SIMD2<Float>,SIMD2<Float>,Float)", "SIMD2<Float>", "simd.refract as @Sendable (SIMD2<Float>, SIMD2<Float>, Float) -> SIMD2<Float>", simd.refract as @Sendable (SIMD2<Float>, SIMD2<Float>, Float) -> SIMD2<Float>)
        добавить("simd.refract(SIMD3<Double>,SIMD3<Double>,Double)", "SIMD3<Double>", "simd.refract as @Sendable (SIMD3<Double>, SIMD3<Double>, Double) -> SIMD3<Double>", simd.refract as @Sendable (SIMD3<Double>, SIMD3<Double>, Double) -> SIMD3<Double>)
        добавить("simd.refract(SIMD3<Float>,SIMD3<Float>,Float)", "SIMD3<Float>", "simd.refract as @Sendable (SIMD3<Float>, SIMD3<Float>, Float) -> SIMD3<Float>", simd.refract as @Sendable (SIMD3<Float>, SIMD3<Float>, Float) -> SIMD3<Float>)
        добавить("simd.refract(SIMD4<Double>,SIMD4<Double>,Double)", "SIMD4<Double>", "simd.refract as @Sendable (SIMD4<Double>, SIMD4<Double>, Double) -> SIMD4<Double>", simd.refract as @Sendable (SIMD4<Double>, SIMD4<Double>, Double) -> SIMD4<Double>)
        добавить("simd.refract(SIMD4<Float>,SIMD4<Float>,Float)", "SIMD4<Float>", "simd.refract as @Sendable (SIMD4<Float>, SIMD4<Float>, Float) -> SIMD4<Float>", simd.refract as @Sendable (SIMD4<Float>, SIMD4<Float>, Float) -> SIMD4<Float>)
        добавить("simd.remainder(simd_double2,simd_double2)", "simd_double2", "simd.remainder as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.remainder as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.remainder(simd_double3,simd_double3)", "simd_double3", "simd.remainder as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.remainder as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.remainder(simd_double4,simd_double4)", "simd_double4", "simd.remainder as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.remainder as @Sendable (simd_double4, simd_double4) -> simd_double4)
    }

    private mutating func часть1632() {
        добавить("simd.remainder(simd_double8,simd_double8)", "simd_double8", "simd.remainder as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.remainder as @Sendable (simd_double8, simd_double8) -> simd_double8)
        добавить("simd.remainder(simd_float16,simd_float16)", "simd_float16", "simd.remainder as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.remainder as @Sendable (simd_float16, simd_float16) -> simd_float16)
        добавить("simd.remainder(simd_float2,simd_float2)", "simd_float2", "simd.remainder as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.remainder as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.remainder(simd_float3,simd_float3)", "simd_float3", "simd.remainder as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.remainder as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.remainder(simd_float4,simd_float4)", "simd_float4", "simd.remainder as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.remainder as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.remainder(simd_float8,simd_float8)", "simd_float8", "simd.remainder as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.remainder as @Sendable (simd_float8, simd_float8) -> simd_float8)
        добавить("simd.round(simd_double2)", "simd_double2", "simd.round as @Sendable (simd_double2) -> simd_double2", simd.round as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.round(simd_double3)", "simd_double3", "simd.round as @Sendable (simd_double3) -> simd_double3", simd.round as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.round(simd_double4)", "simd_double4", "simd.round as @Sendable (simd_double4) -> simd_double4", simd.round as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.round(simd_double8)", "simd_double8", "simd.round as @Sendable (simd_double8) -> simd_double8", simd.round as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.round(simd_float16)", "simd_float16", "simd.round as @Sendable (simd_float16) -> simd_float16", simd.round as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.round(simd_float2)", "simd_float2", "simd.round as @Sendable (simd_float2) -> simd_float2", simd.round as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.round(simd_float3)", "simd_float3", "simd.round as @Sendable (simd_float3) -> simd_float3", simd.round as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.round(simd_float4)", "simd_float4", "simd.round as @Sendable (simd_float4) -> simd_float4", simd.round as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.round(simd_float8)", "simd_float8", "simd.round as @Sendable (simd_float8) -> simd_float8", simd.round as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.rsqrt(Double)", "Double", "simd.rsqrt as @Sendable (Double) -> Double", simd.rsqrt as @Sendable (Double) -> Double)
        добавить("simd.rsqrt(Float)", "Float", "simd.rsqrt as @Sendable (Float) -> Float", simd.rsqrt as @Sendable (Float) -> Float)
        добавить("simd.rsqrt(SIMD2<Double>)", "SIMD2<Double>", "simd.rsqrt as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.rsqrt as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.rsqrt(SIMD2<Float>)", "SIMD2<Float>", "simd.rsqrt as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.rsqrt as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.rsqrt(SIMD3<Double>)", "SIMD3<Double>", "simd.rsqrt as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.rsqrt as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.rsqrt(SIMD3<Float>)", "SIMD3<Float>", "simd.rsqrt as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.rsqrt as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.rsqrt(SIMD4<Double>)", "SIMD4<Double>", "simd.rsqrt as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.rsqrt as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.rsqrt(SIMD4<Float>)", "SIMD4<Float>", "simd.rsqrt as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.rsqrt as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.sign(Double)", "Double", "simd.sign as @Sendable (Double) -> Double", simd.sign as @Sendable (Double) -> Double)
        добавить("simd.sign(Float)", "Float", "simd.sign as @Sendable (Float) -> Float", simd.sign as @Sendable (Float) -> Float)
        добавить("simd.sign(SIMD2<Double>)", "SIMD2<Double>", "simd.sign as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.sign as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.sign(SIMD2<Float>)", "SIMD2<Float>", "simd.sign as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.sign as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.sign(SIMD3<Double>)", "SIMD3<Double>", "simd.sign as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.sign as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.sign(SIMD3<Float>)", "SIMD3<Float>", "simd.sign as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.sign as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.sign(SIMD4<Double>)", "SIMD4<Double>", "simd.sign as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.sign as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.sign(SIMD4<Float>)", "SIMD4<Float>", "simd.sign as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.sign as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.simd_abs(simd_char16)", "simd_char16", "simd.simd_abs as @Sendable (simd_char16) -> simd_char16", simd.simd_abs as @Sendable (simd_char16) -> simd_char16)
        добавить("simd.simd_abs(simd_char2)", "simd_char2", "simd.simd_abs as @Sendable (simd_char2) -> simd_char2", simd.simd_abs as @Sendable (simd_char2) -> simd_char2)
        добавить("simd.simd_abs(simd_char3)", "simd_char3", "simd.simd_abs as @Sendable (simd_char3) -> simd_char3", simd.simd_abs as @Sendable (simd_char3) -> simd_char3)
        добавить("simd.simd_abs(simd_char32)", "simd_char32", "simd.simd_abs as @Sendable (simd_char32) -> simd_char32", simd.simd_abs as @Sendable (simd_char32) -> simd_char32)
        добавить("simd.simd_abs(simd_char4)", "simd_char4", "simd.simd_abs as @Sendable (simd_char4) -> simd_char4", simd.simd_abs as @Sendable (simd_char4) -> simd_char4)
        добавить("simd.simd_abs(simd_char64)", "simd_char64", "simd.simd_abs as @Sendable (simd_char64) -> simd_char64", simd.simd_abs as @Sendable (simd_char64) -> simd_char64)
        добавить("simd.simd_abs(simd_char8)", "simd_char8", "simd.simd_abs as @Sendable (simd_char8) -> simd_char8", simd.simd_abs as @Sendable (simd_char8) -> simd_char8)
        добавить("simd.simd_abs(simd_double2)", "simd_double2", "simd.simd_abs as @Sendable (simd_double2) -> simd_double2", simd.simd_abs as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_abs(simd_double3)", "simd_double3", "simd.simd_abs as @Sendable (simd_double3) -> simd_double3", simd.simd_abs as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_abs(simd_double4)", "simd_double4", "simd.simd_abs as @Sendable (simd_double4) -> simd_double4", simd.simd_abs as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_abs(simd_double8)", "simd_double8", "simd.simd_abs as @Sendable (simd_double8) -> simd_double8", simd.simd_abs as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_abs(simd_float16)", "simd_float16", "simd.simd_abs as @Sendable (simd_float16) -> simd_float16", simd.simd_abs as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_abs(simd_float2)", "simd_float2", "simd.simd_abs as @Sendable (simd_float2) -> simd_float2", simd.simd_abs as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_abs(simd_float3)", "simd_float3", "simd.simd_abs as @Sendable (simd_float3) -> simd_float3", simd.simd_abs as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_abs(simd_float4)", "simd_float4", "simd.simd_abs as @Sendable (simd_float4) -> simd_float4", simd.simd_abs as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_abs(simd_float8)", "simd_float8", "simd.simd_abs as @Sendable (simd_float8) -> simd_float8", simd.simd_abs as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_abs(simd_half16)", "simd_half16", "simd.simd_abs as @Sendable (simd_half16) -> simd_half16", simd.simd_abs as @Sendable (simd_half16) -> simd_half16)
        #endif
    }

    private mutating func часть1680() {
        #if arch(arm64)
        добавить("simd.simd_abs(simd_half2)", "simd_half2", "simd.simd_abs as @Sendable (simd_half2) -> simd_half2", simd.simd_abs as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_abs(simd_half3)", "simd_half3", "simd.simd_abs as @Sendable (simd_half3) -> simd_half3", simd.simd_abs as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_abs(simd_half32)", "simd_half32", "simd.simd_abs as @Sendable (simd_half32) -> simd_half32", simd.simd_abs as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_abs(simd_half4)", "simd_half4", "simd.simd_abs as @Sendable (simd_half4) -> simd_half4", simd.simd_abs as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_abs(simd_half8)", "simd_half8", "simd.simd_abs as @Sendable (simd_half8) -> simd_half8", simd.simd_abs as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_abs(simd_int16)", "simd_int16", "simd.simd_abs as @Sendable (simd_int16) -> simd_int16", simd.simd_abs as @Sendable (simd_int16) -> simd_int16)
        добавить("simd.simd_abs(simd_int2)", "simd_int2", "simd.simd_abs as @Sendable (simd_int2) -> simd_int2", simd.simd_abs as @Sendable (simd_int2) -> simd_int2)
        добавить("simd.simd_abs(simd_int3)", "simd_int3", "simd.simd_abs as @Sendable (simd_int3) -> simd_int3", simd.simd_abs as @Sendable (simd_int3) -> simd_int3)
        добавить("simd.simd_abs(simd_int4)", "simd_int4", "simd.simd_abs as @Sendable (simd_int4) -> simd_int4", simd.simd_abs as @Sendable (simd_int4) -> simd_int4)
        добавить("simd.simd_abs(simd_int8)", "simd_int8", "simd.simd_abs as @Sendable (simd_int8) -> simd_int8", simd.simd_abs as @Sendable (simd_int8) -> simd_int8)
        добавить("simd.simd_abs(simd_long2)", "simd_long2", "simd.simd_abs as @Sendable (simd_long2) -> simd_long2", simd.simd_abs as @Sendable (simd_long2) -> simd_long2)
        добавить("simd.simd_abs(simd_long3)", "simd_long3", "simd.simd_abs as @Sendable (simd_long3) -> simd_long3", simd.simd_abs as @Sendable (simd_long3) -> simd_long3)
        добавить("simd.simd_abs(simd_long4)", "simd_long4", "simd.simd_abs as @Sendable (simd_long4) -> simd_long4", simd.simd_abs as @Sendable (simd_long4) -> simd_long4)
        добавить("simd.simd_abs(simd_long8)", "simd_long8", "simd.simd_abs as @Sendable (simd_long8) -> simd_long8", simd.simd_abs as @Sendable (simd_long8) -> simd_long8)
        добавить("simd.simd_abs(simd_short16)", "simd_short16", "simd.simd_abs as @Sendable (simd_short16) -> simd_short16", simd.simd_abs as @Sendable (simd_short16) -> simd_short16)
        добавить("simd.simd_abs(simd_short2)", "simd_short2", "simd.simd_abs as @Sendable (simd_short2) -> simd_short2", simd.simd_abs as @Sendable (simd_short2) -> simd_short2)
        добавить("simd.simd_abs(simd_short3)", "simd_short3", "simd.simd_abs as @Sendable (simd_short3) -> simd_short3", simd.simd_abs as @Sendable (simd_short3) -> simd_short3)
        добавить("simd.simd_abs(simd_short32)", "simd_short32", "simd.simd_abs as @Sendable (simd_short32) -> simd_short32", simd.simd_abs as @Sendable (simd_short32) -> simd_short32)
        добавить("simd.simd_abs(simd_short4)", "simd_short4", "simd.simd_abs as @Sendable (simd_short4) -> simd_short4", simd.simd_abs as @Sendable (simd_short4) -> simd_short4)
        добавить("simd.simd_abs(simd_short8)", "simd_short8", "simd.simd_abs as @Sendable (simd_short8) -> simd_short8", simd.simd_abs as @Sendable (simd_short8) -> simd_short8)
        добавить("simd.simd_all(simd_char16)", "simd_bool", "simd.simd_all as @Sendable (simd_char16) -> simd_bool", simd.simd_all as @Sendable (simd_char16) -> simd_bool)
        добавить("simd.simd_all(simd_char2)", "simd_bool", "simd.simd_all as @Sendable (simd_char2) -> simd_bool", simd.simd_all as @Sendable (simd_char2) -> simd_bool)
        добавить("simd.simd_all(simd_char3)", "simd_bool", "simd.simd_all as @Sendable (simd_char3) -> simd_bool", simd.simd_all as @Sendable (simd_char3) -> simd_bool)
        добавить("simd.simd_all(simd_char32)", "simd_bool", "simd.simd_all as @Sendable (simd_char32) -> simd_bool", simd.simd_all as @Sendable (simd_char32) -> simd_bool)
        добавить("simd.simd_all(simd_char4)", "simd_bool", "simd.simd_all as @Sendable (simd_char4) -> simd_bool", simd.simd_all as @Sendable (simd_char4) -> simd_bool)
        добавить("simd.simd_all(simd_char64)", "simd_bool", "simd.simd_all as @Sendable (simd_char64) -> simd_bool", simd.simd_all as @Sendable (simd_char64) -> simd_bool)
        добавить("simd.simd_all(simd_char8)", "simd_bool", "simd.simd_all as @Sendable (simd_char8) -> simd_bool", simd.simd_all as @Sendable (simd_char8) -> simd_bool)
        добавить("simd.simd_all(simd_int16)", "simd_bool", "simd.simd_all as @Sendable (simd_int16) -> simd_bool", simd.simd_all as @Sendable (simd_int16) -> simd_bool)
        добавить("simd.simd_all(simd_int2)", "simd_bool", "simd.simd_all as @Sendable (simd_int2) -> simd_bool", simd.simd_all as @Sendable (simd_int2) -> simd_bool)
        добавить("simd.simd_all(simd_int3)", "simd_bool", "simd.simd_all as @Sendable (simd_int3) -> simd_bool", simd.simd_all as @Sendable (simd_int3) -> simd_bool)
        добавить("simd.simd_all(simd_int4)", "simd_bool", "simd.simd_all as @Sendable (simd_int4) -> simd_bool", simd.simd_all as @Sendable (simd_int4) -> simd_bool)
        добавить("simd.simd_all(simd_int8)", "simd_bool", "simd.simd_all as @Sendable (simd_int8) -> simd_bool", simd.simd_all as @Sendable (simd_int8) -> simd_bool)
        добавить("simd.simd_all(simd_long2)", "simd_bool", "simd.simd_all as @Sendable (simd_long2) -> simd_bool", simd.simd_all as @Sendable (simd_long2) -> simd_bool)
        добавить("simd.simd_all(simd_long3)", "simd_bool", "simd.simd_all as @Sendable (simd_long3) -> simd_bool", simd.simd_all as @Sendable (simd_long3) -> simd_bool)
        добавить("simd.simd_all(simd_long4)", "simd_bool", "simd.simd_all as @Sendable (simd_long4) -> simd_bool", simd.simd_all as @Sendable (simd_long4) -> simd_bool)
        добавить("simd.simd_all(simd_long8)", "simd_bool", "simd.simd_all as @Sendable (simd_long8) -> simd_bool", simd.simd_all as @Sendable (simd_long8) -> simd_bool)
        добавить("simd.simd_all(simd_short16)", "simd_bool", "simd.simd_all as @Sendable (simd_short16) -> simd_bool", simd.simd_all as @Sendable (simd_short16) -> simd_bool)
        добавить("simd.simd_all(simd_short2)", "simd_bool", "simd.simd_all as @Sendable (simd_short2) -> simd_bool", simd.simd_all as @Sendable (simd_short2) -> simd_bool)
        добавить("simd.simd_all(simd_short3)", "simd_bool", "simd.simd_all as @Sendable (simd_short3) -> simd_bool", simd.simd_all as @Sendable (simd_short3) -> simd_bool)
        добавить("simd.simd_all(simd_short32)", "simd_bool", "simd.simd_all as @Sendable (simd_short32) -> simd_bool", simd.simd_all as @Sendable (simd_short32) -> simd_bool)
        добавить("simd.simd_all(simd_short4)", "simd_bool", "simd.simd_all as @Sendable (simd_short4) -> simd_bool", simd.simd_all as @Sendable (simd_short4) -> simd_bool)
        добавить("simd.simd_all(simd_short8)", "simd_bool", "simd.simd_all as @Sendable (simd_short8) -> simd_bool", simd.simd_all as @Sendable (simd_short8) -> simd_bool)
        добавить("simd.simd_all(simd_uchar16)", "simd_bool", "simd.simd_all as @Sendable (simd_uchar16) -> simd_bool", simd.simd_all as @Sendable (simd_uchar16) -> simd_bool)
        добавить("simd.simd_all(simd_uchar2)", "simd_bool", "simd.simd_all as @Sendable (simd_uchar2) -> simd_bool", simd.simd_all as @Sendable (simd_uchar2) -> simd_bool)
        добавить("simd.simd_all(simd_uchar3)", "simd_bool", "simd.simd_all as @Sendable (simd_uchar3) -> simd_bool", simd.simd_all as @Sendable (simd_uchar3) -> simd_bool)
        добавить("simd.simd_all(simd_uchar32)", "simd_bool", "simd.simd_all as @Sendable (simd_uchar32) -> simd_bool", simd.simd_all as @Sendable (simd_uchar32) -> simd_bool)
        добавить("simd.simd_all(simd_uchar4)", "simd_bool", "simd.simd_all as @Sendable (simd_uchar4) -> simd_bool", simd.simd_all as @Sendable (simd_uchar4) -> simd_bool)
        добавить("simd.simd_all(simd_uchar64)", "simd_bool", "simd.simd_all as @Sendable (simd_uchar64) -> simd_bool", simd.simd_all as @Sendable (simd_uchar64) -> simd_bool)
    }

    private mutating func часть1728() {
        добавить("simd.simd_all(simd_uchar8)", "simd_bool", "simd.simd_all as @Sendable (simd_uchar8) -> simd_bool", simd.simd_all as @Sendable (simd_uchar8) -> simd_bool)
        добавить("simd.simd_all(simd_uint16)", "simd_bool", "simd.simd_all as @Sendable (simd_uint16) -> simd_bool", simd.simd_all as @Sendable (simd_uint16) -> simd_bool)
        добавить("simd.simd_all(simd_uint2)", "simd_bool", "simd.simd_all as @Sendable (simd_uint2) -> simd_bool", simd.simd_all as @Sendable (simd_uint2) -> simd_bool)
        добавить("simd.simd_all(simd_uint3)", "simd_bool", "simd.simd_all as @Sendable (simd_uint3) -> simd_bool", simd.simd_all as @Sendable (simd_uint3) -> simd_bool)
        добавить("simd.simd_all(simd_uint4)", "simd_bool", "simd.simd_all as @Sendable (simd_uint4) -> simd_bool", simd.simd_all as @Sendable (simd_uint4) -> simd_bool)
        добавить("simd.simd_all(simd_uint8)", "simd_bool", "simd.simd_all as @Sendable (simd_uint8) -> simd_bool", simd.simd_all as @Sendable (simd_uint8) -> simd_bool)
        добавить("simd.simd_all(simd_ulong2)", "simd_bool", "simd.simd_all as @Sendable (simd_ulong2) -> simd_bool", simd.simd_all as @Sendable (simd_ulong2) -> simd_bool)
        добавить("simd.simd_all(simd_ulong3)", "simd_bool", "simd.simd_all as @Sendable (simd_ulong3) -> simd_bool", simd.simd_all as @Sendable (simd_ulong3) -> simd_bool)
        добавить("simd.simd_all(simd_ulong4)", "simd_bool", "simd.simd_all as @Sendable (simd_ulong4) -> simd_bool", simd.simd_all as @Sendable (simd_ulong4) -> simd_bool)
        добавить("simd.simd_all(simd_ulong8)", "simd_bool", "simd.simd_all as @Sendable (simd_ulong8) -> simd_bool", simd.simd_all as @Sendable (simd_ulong8) -> simd_bool)
        добавить("simd.simd_all(simd_ushort16)", "simd_bool", "simd.simd_all as @Sendable (simd_ushort16) -> simd_bool", simd.simd_all as @Sendable (simd_ushort16) -> simd_bool)
        добавить("simd.simd_all(simd_ushort2)", "simd_bool", "simd.simd_all as @Sendable (simd_ushort2) -> simd_bool", simd.simd_all as @Sendable (simd_ushort2) -> simd_bool)
        добавить("simd.simd_all(simd_ushort3)", "simd_bool", "simd.simd_all as @Sendable (simd_ushort3) -> simd_bool", simd.simd_all as @Sendable (simd_ushort3) -> simd_bool)
        добавить("simd.simd_all(simd_ushort32)", "simd_bool", "simd.simd_all as @Sendable (simd_ushort32) -> simd_bool", simd.simd_all as @Sendable (simd_ushort32) -> simd_bool)
        добавить("simd.simd_all(simd_ushort4)", "simd_bool", "simd.simd_all as @Sendable (simd_ushort4) -> simd_bool", simd.simd_all as @Sendable (simd_ushort4) -> simd_bool)
        добавить("simd.simd_all(simd_ushort8)", "simd_bool", "simd.simd_all as @Sendable (simd_ushort8) -> simd_bool", simd.simd_all as @Sendable (simd_ushort8) -> simd_bool)
        добавить("simd.simd_any(simd_char16)", "simd_bool", "simd.simd_any as @Sendable (simd_char16) -> simd_bool", simd.simd_any as @Sendable (simd_char16) -> simd_bool)
        добавить("simd.simd_any(simd_char2)", "simd_bool", "simd.simd_any as @Sendable (simd_char2) -> simd_bool", simd.simd_any as @Sendable (simd_char2) -> simd_bool)
        добавить("simd.simd_any(simd_char3)", "simd_bool", "simd.simd_any as @Sendable (simd_char3) -> simd_bool", simd.simd_any as @Sendable (simd_char3) -> simd_bool)
        добавить("simd.simd_any(simd_char32)", "simd_bool", "simd.simd_any as @Sendable (simd_char32) -> simd_bool", simd.simd_any as @Sendable (simd_char32) -> simd_bool)
        добавить("simd.simd_any(simd_char4)", "simd_bool", "simd.simd_any as @Sendable (simd_char4) -> simd_bool", simd.simd_any as @Sendable (simd_char4) -> simd_bool)
        добавить("simd.simd_any(simd_char64)", "simd_bool", "simd.simd_any as @Sendable (simd_char64) -> simd_bool", simd.simd_any as @Sendable (simd_char64) -> simd_bool)
        добавить("simd.simd_any(simd_char8)", "simd_bool", "simd.simd_any as @Sendable (simd_char8) -> simd_bool", simd.simd_any as @Sendable (simd_char8) -> simd_bool)
        добавить("simd.simd_any(simd_int16)", "simd_bool", "simd.simd_any as @Sendable (simd_int16) -> simd_bool", simd.simd_any as @Sendable (simd_int16) -> simd_bool)
        добавить("simd.simd_any(simd_int2)", "simd_bool", "simd.simd_any as @Sendable (simd_int2) -> simd_bool", simd.simd_any as @Sendable (simd_int2) -> simd_bool)
        добавить("simd.simd_any(simd_int3)", "simd_bool", "simd.simd_any as @Sendable (simd_int3) -> simd_bool", simd.simd_any as @Sendable (simd_int3) -> simd_bool)
        добавить("simd.simd_any(simd_int4)", "simd_bool", "simd.simd_any as @Sendable (simd_int4) -> simd_bool", simd.simd_any as @Sendable (simd_int4) -> simd_bool)
        добавить("simd.simd_any(simd_int8)", "simd_bool", "simd.simd_any as @Sendable (simd_int8) -> simd_bool", simd.simd_any as @Sendable (simd_int8) -> simd_bool)
        добавить("simd.simd_any(simd_long2)", "simd_bool", "simd.simd_any as @Sendable (simd_long2) -> simd_bool", simd.simd_any as @Sendable (simd_long2) -> simd_bool)
        добавить("simd.simd_any(simd_long3)", "simd_bool", "simd.simd_any as @Sendable (simd_long3) -> simd_bool", simd.simd_any as @Sendable (simd_long3) -> simd_bool)
        добавить("simd.simd_any(simd_long4)", "simd_bool", "simd.simd_any as @Sendable (simd_long4) -> simd_bool", simd.simd_any as @Sendable (simd_long4) -> simd_bool)
        добавить("simd.simd_any(simd_long8)", "simd_bool", "simd.simd_any as @Sendable (simd_long8) -> simd_bool", simd.simd_any as @Sendable (simd_long8) -> simd_bool)
        добавить("simd.simd_any(simd_short16)", "simd_bool", "simd.simd_any as @Sendable (simd_short16) -> simd_bool", simd.simd_any as @Sendable (simd_short16) -> simd_bool)
        добавить("simd.simd_any(simd_short2)", "simd_bool", "simd.simd_any as @Sendable (simd_short2) -> simd_bool", simd.simd_any as @Sendable (simd_short2) -> simd_bool)
        добавить("simd.simd_any(simd_short3)", "simd_bool", "simd.simd_any as @Sendable (simd_short3) -> simd_bool", simd.simd_any as @Sendable (simd_short3) -> simd_bool)
        добавить("simd.simd_any(simd_short32)", "simd_bool", "simd.simd_any as @Sendable (simd_short32) -> simd_bool", simd.simd_any as @Sendable (simd_short32) -> simd_bool)
        добавить("simd.simd_any(simd_short4)", "simd_bool", "simd.simd_any as @Sendable (simd_short4) -> simd_bool", simd.simd_any as @Sendable (simd_short4) -> simd_bool)
        добавить("simd.simd_any(simd_short8)", "simd_bool", "simd.simd_any as @Sendable (simd_short8) -> simd_bool", simd.simd_any as @Sendable (simd_short8) -> simd_bool)
        добавить("simd.simd_any(simd_uchar16)", "simd_bool", "simd.simd_any as @Sendable (simd_uchar16) -> simd_bool", simd.simd_any as @Sendable (simd_uchar16) -> simd_bool)
        добавить("simd.simd_any(simd_uchar2)", "simd_bool", "simd.simd_any as @Sendable (simd_uchar2) -> simd_bool", simd.simd_any as @Sendable (simd_uchar2) -> simd_bool)
        добавить("simd.simd_any(simd_uchar3)", "simd_bool", "simd.simd_any as @Sendable (simd_uchar3) -> simd_bool", simd.simd_any as @Sendable (simd_uchar3) -> simd_bool)
        добавить("simd.simd_any(simd_uchar32)", "simd_bool", "simd.simd_any as @Sendable (simd_uchar32) -> simd_bool", simd.simd_any as @Sendable (simd_uchar32) -> simd_bool)
        добавить("simd.simd_any(simd_uchar4)", "simd_bool", "simd.simd_any as @Sendable (simd_uchar4) -> simd_bool", simd.simd_any as @Sendable (simd_uchar4) -> simd_bool)
        добавить("simd.simd_any(simd_uchar64)", "simd_bool", "simd.simd_any as @Sendable (simd_uchar64) -> simd_bool", simd.simd_any as @Sendable (simd_uchar64) -> simd_bool)
        добавить("simd.simd_any(simd_uchar8)", "simd_bool", "simd.simd_any as @Sendable (simd_uchar8) -> simd_bool", simd.simd_any as @Sendable (simd_uchar8) -> simd_bool)
        добавить("simd.simd_any(simd_uint16)", "simd_bool", "simd.simd_any as @Sendable (simd_uint16) -> simd_bool", simd.simd_any as @Sendable (simd_uint16) -> simd_bool)
        добавить("simd.simd_any(simd_uint2)", "simd_bool", "simd.simd_any as @Sendable (simd_uint2) -> simd_bool", simd.simd_any as @Sendable (simd_uint2) -> simd_bool)
        добавить("simd.simd_any(simd_uint3)", "simd_bool", "simd.simd_any as @Sendable (simd_uint3) -> simd_bool", simd.simd_any as @Sendable (simd_uint3) -> simd_bool)
    }

    private mutating func часть1776() {
        добавить("simd.simd_any(simd_uint4)", "simd_bool", "simd.simd_any as @Sendable (simd_uint4) -> simd_bool", simd.simd_any as @Sendable (simd_uint4) -> simd_bool)
        добавить("simd.simd_any(simd_uint8)", "simd_bool", "simd.simd_any as @Sendable (simd_uint8) -> simd_bool", simd.simd_any as @Sendable (simd_uint8) -> simd_bool)
        добавить("simd.simd_any(simd_ulong2)", "simd_bool", "simd.simd_any as @Sendable (simd_ulong2) -> simd_bool", simd.simd_any as @Sendable (simd_ulong2) -> simd_bool)
        добавить("simd.simd_any(simd_ulong3)", "simd_bool", "simd.simd_any as @Sendable (simd_ulong3) -> simd_bool", simd.simd_any as @Sendable (simd_ulong3) -> simd_bool)
        добавить("simd.simd_any(simd_ulong4)", "simd_bool", "simd.simd_any as @Sendable (simd_ulong4) -> simd_bool", simd.simd_any as @Sendable (simd_ulong4) -> simd_bool)
        добавить("simd.simd_any(simd_ulong8)", "simd_bool", "simd.simd_any as @Sendable (simd_ulong8) -> simd_bool", simd.simd_any as @Sendable (simd_ulong8) -> simd_bool)
        добавить("simd.simd_any(simd_ushort16)", "simd_bool", "simd.simd_any as @Sendable (simd_ushort16) -> simd_bool", simd.simd_any as @Sendable (simd_ushort16) -> simd_bool)
        добавить("simd.simd_any(simd_ushort2)", "simd_bool", "simd.simd_any as @Sendable (simd_ushort2) -> simd_bool", simd.simd_any as @Sendable (simd_ushort2) -> simd_bool)
        добавить("simd.simd_any(simd_ushort3)", "simd_bool", "simd.simd_any as @Sendable (simd_ushort3) -> simd_bool", simd.simd_any as @Sendable (simd_ushort3) -> simd_bool)
        добавить("simd.simd_any(simd_ushort32)", "simd_bool", "simd.simd_any as @Sendable (simd_ushort32) -> simd_bool", simd.simd_any as @Sendable (simd_ushort32) -> simd_bool)
        добавить("simd.simd_any(simd_ushort4)", "simd_bool", "simd.simd_any as @Sendable (simd_ushort4) -> simd_bool", simd.simd_any as @Sendable (simd_ushort4) -> simd_bool)
        добавить("simd.simd_any(simd_ushort8)", "simd_bool", "simd.simd_any as @Sendable (simd_ushort8) -> simd_bool", simd.simd_any as @Sendable (simd_ushort8) -> simd_bool)
        добавить("simd.simd_bitselect(simd_char16,simd_char16,simd_char16)", "simd_char16", "simd.simd_bitselect as @Sendable (simd_char16, simd_char16, simd_char16) -> simd_char16", simd.simd_bitselect as @Sendable (simd_char16, simd_char16, simd_char16) -> simd_char16)
        добавить("simd.simd_bitselect(simd_char2,simd_char2,simd_char2)", "simd_char2", "simd.simd_bitselect as @Sendable (simd_char2, simd_char2, simd_char2) -> simd_char2", simd.simd_bitselect as @Sendable (simd_char2, simd_char2, simd_char2) -> simd_char2)
        добавить("simd.simd_bitselect(simd_char3,simd_char3,simd_char3)", "simd_char3", "simd.simd_bitselect as @Sendable (simd_char3, simd_char3, simd_char3) -> simd_char3", simd.simd_bitselect as @Sendable (simd_char3, simd_char3, simd_char3) -> simd_char3)
        добавить("simd.simd_bitselect(simd_char32,simd_char32,simd_char32)", "simd_char32", "simd.simd_bitselect as @Sendable (simd_char32, simd_char32, simd_char32) -> simd_char32", simd.simd_bitselect as @Sendable (simd_char32, simd_char32, simd_char32) -> simd_char32)
        добавить("simd.simd_bitselect(simd_char4,simd_char4,simd_char4)", "simd_char4", "simd.simd_bitselect as @Sendable (simd_char4, simd_char4, simd_char4) -> simd_char4", simd.simd_bitselect as @Sendable (simd_char4, simd_char4, simd_char4) -> simd_char4)
        добавить("simd.simd_bitselect(simd_char64,simd_char64,simd_char64)", "simd_char64", "simd.simd_bitselect as @Sendable (simd_char64, simd_char64, simd_char64) -> simd_char64", simd.simd_bitselect as @Sendable (simd_char64, simd_char64, simd_char64) -> simd_char64)
        добавить("simd.simd_bitselect(simd_char8,simd_char8,simd_char8)", "simd_char8", "simd.simd_bitselect as @Sendable (simd_char8, simd_char8, simd_char8) -> simd_char8", simd.simd_bitselect as @Sendable (simd_char8, simd_char8, simd_char8) -> simd_char8)
        добавить("simd.simd_bitselect(simd_double2,simd_double2,simd_long2)", "simd_double2", "simd.simd_bitselect as @Sendable (simd_double2, simd_double2, simd_long2) -> simd_double2", simd.simd_bitselect as @Sendable (simd_double2, simd_double2, simd_long2) -> simd_double2)
        добавить("simd.simd_bitselect(simd_double3,simd_double3,simd_long3)", "simd_double3", "simd.simd_bitselect as @Sendable (simd_double3, simd_double3, simd_long3) -> simd_double3", simd.simd_bitselect as @Sendable (simd_double3, simd_double3, simd_long3) -> simd_double3)
        добавить("simd.simd_bitselect(simd_double4,simd_double4,simd_long4)", "simd_double4", "simd.simd_bitselect as @Sendable (simd_double4, simd_double4, simd_long4) -> simd_double4", simd.simd_bitselect as @Sendable (simd_double4, simd_double4, simd_long4) -> simd_double4)
        добавить("simd.simd_bitselect(simd_double8,simd_double8,simd_long8)", "simd_double8", "simd.simd_bitselect as @Sendable (simd_double8, simd_double8, simd_long8) -> simd_double8", simd.simd_bitselect as @Sendable (simd_double8, simd_double8, simd_long8) -> simd_double8)
        добавить("simd.simd_bitselect(simd_float16,simd_float16,simd_int16)", "simd_float16", "simd.simd_bitselect as @Sendable (simd_float16, simd_float16, simd_int16) -> simd_float16", simd.simd_bitselect as @Sendable (simd_float16, simd_float16, simd_int16) -> simd_float16)
        добавить("simd.simd_bitselect(simd_float2,simd_float2,simd_int2)", "simd_float2", "simd.simd_bitselect as @Sendable (simd_float2, simd_float2, simd_int2) -> simd_float2", simd.simd_bitselect as @Sendable (simd_float2, simd_float2, simd_int2) -> simd_float2)
        добавить("simd.simd_bitselect(simd_float3,simd_float3,simd_int3)", "simd_float3", "simd.simd_bitselect as @Sendable (simd_float3, simd_float3, simd_int3) -> simd_float3", simd.simd_bitselect as @Sendable (simd_float3, simd_float3, simd_int3) -> simd_float3)
        добавить("simd.simd_bitselect(simd_float4,simd_float4,simd_int4)", "simd_float4", "simd.simd_bitselect as @Sendable (simd_float4, simd_float4, simd_int4) -> simd_float4", simd.simd_bitselect as @Sendable (simd_float4, simd_float4, simd_int4) -> simd_float4)
        добавить("simd.simd_bitselect(simd_float8,simd_float8,simd_int8)", "simd_float8", "simd.simd_bitselect as @Sendable (simd_float8, simd_float8, simd_int8) -> simd_float8", simd.simd_bitselect as @Sendable (simd_float8, simd_float8, simd_int8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_bitselect(simd_half16,simd_half16,simd_short16)", "simd_half16", "simd.simd_bitselect as @Sendable (simd_half16, simd_half16, simd_short16) -> simd_half16", simd.simd_bitselect as @Sendable (simd_half16, simd_half16, simd_short16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_bitselect(simd_half2,simd_half2,simd_short2)", "simd_half2", "simd.simd_bitselect as @Sendable (simd_half2, simd_half2, simd_short2) -> simd_half2", simd.simd_bitselect as @Sendable (simd_half2, simd_half2, simd_short2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_bitselect(simd_half3,simd_half3,simd_short3)", "simd_half3", "simd.simd_bitselect as @Sendable (simd_half3, simd_half3, simd_short3) -> simd_half3", simd.simd_bitselect as @Sendable (simd_half3, simd_half3, simd_short3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_bitselect(simd_half32,simd_half32,simd_short32)", "simd_half32", "simd.simd_bitselect as @Sendable (simd_half32, simd_half32, simd_short32) -> simd_half32", simd.simd_bitselect as @Sendable (simd_half32, simd_half32, simd_short32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_bitselect(simd_half4,simd_half4,simd_short4)", "simd_half4", "simd.simd_bitselect as @Sendable (simd_half4, simd_half4, simd_short4) -> simd_half4", simd.simd_bitselect as @Sendable (simd_half4, simd_half4, simd_short4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_bitselect(simd_half8,simd_half8,simd_short8)", "simd_half8", "simd.simd_bitselect as @Sendable (simd_half8, simd_half8, simd_short8) -> simd_half8", simd.simd_bitselect as @Sendable (simd_half8, simd_half8, simd_short8) -> simd_half8)
        #endif
        добавить("simd.simd_bitselect(simd_int16,simd_int16,simd_int16)", "simd_int16", "simd.simd_bitselect as @Sendable (simd_int16, simd_int16, simd_int16) -> simd_int16", simd.simd_bitselect as @Sendable (simd_int16, simd_int16, simd_int16) -> simd_int16)
        добавить("simd.simd_bitselect(simd_int2,simd_int2,simd_int2)", "simd_int2", "simd.simd_bitselect as @Sendable (simd_int2, simd_int2, simd_int2) -> simd_int2", simd.simd_bitselect as @Sendable (simd_int2, simd_int2, simd_int2) -> simd_int2)
        добавить("simd.simd_bitselect(simd_int3,simd_int3,simd_int3)", "simd_int3", "simd.simd_bitselect as @Sendable (simd_int3, simd_int3, simd_int3) -> simd_int3", simd.simd_bitselect as @Sendable (simd_int3, simd_int3, simd_int3) -> simd_int3)
        добавить("simd.simd_bitselect(simd_int4,simd_int4,simd_int4)", "simd_int4", "simd.simd_bitselect as @Sendable (simd_int4, simd_int4, simd_int4) -> simd_int4", simd.simd_bitselect as @Sendable (simd_int4, simd_int4, simd_int4) -> simd_int4)
        добавить("simd.simd_bitselect(simd_int8,simd_int8,simd_int8)", "simd_int8", "simd.simd_bitselect as @Sendable (simd_int8, simd_int8, simd_int8) -> simd_int8", simd.simd_bitselect as @Sendable (simd_int8, simd_int8, simd_int8) -> simd_int8)
        добавить("simd.simd_bitselect(simd_long2,simd_long2,simd_long2)", "simd_long2", "simd.simd_bitselect as @Sendable (simd_long2, simd_long2, simd_long2) -> simd_long2", simd.simd_bitselect as @Sendable (simd_long2, simd_long2, simd_long2) -> simd_long2)
        добавить("simd.simd_bitselect(simd_long3,simd_long3,simd_long3)", "simd_long3", "simd.simd_bitselect as @Sendable (simd_long3, simd_long3, simd_long3) -> simd_long3", simd.simd_bitselect as @Sendable (simd_long3, simd_long3, simd_long3) -> simd_long3)
        добавить("simd.simd_bitselect(simd_long4,simd_long4,simd_long4)", "simd_long4", "simd.simd_bitselect as @Sendable (simd_long4, simd_long4, simd_long4) -> simd_long4", simd.simd_bitselect as @Sendable (simd_long4, simd_long4, simd_long4) -> simd_long4)
        добавить("simd.simd_bitselect(simd_long8,simd_long8,simd_long8)", "simd_long8", "simd.simd_bitselect as @Sendable (simd_long8, simd_long8, simd_long8) -> simd_long8", simd.simd_bitselect as @Sendable (simd_long8, simd_long8, simd_long8) -> simd_long8)
        добавить("simd.simd_bitselect(simd_short16,simd_short16,simd_short16)", "simd_short16", "simd.simd_bitselect as @Sendable (simd_short16, simd_short16, simd_short16) -> simd_short16", simd.simd_bitselect as @Sendable (simd_short16, simd_short16, simd_short16) -> simd_short16)
        добавить("simd.simd_bitselect(simd_short2,simd_short2,simd_short2)", "simd_short2", "simd.simd_bitselect as @Sendable (simd_short2, simd_short2, simd_short2) -> simd_short2", simd.simd_bitselect as @Sendable (simd_short2, simd_short2, simd_short2) -> simd_short2)
        добавить("simd.simd_bitselect(simd_short3,simd_short3,simd_short3)", "simd_short3", "simd.simd_bitselect as @Sendable (simd_short3, simd_short3, simd_short3) -> simd_short3", simd.simd_bitselect as @Sendable (simd_short3, simd_short3, simd_short3) -> simd_short3)
        добавить("simd.simd_bitselect(simd_short32,simd_short32,simd_short32)", "simd_short32", "simd.simd_bitselect as @Sendable (simd_short32, simd_short32, simd_short32) -> simd_short32", simd.simd_bitselect as @Sendable (simd_short32, simd_short32, simd_short32) -> simd_short32)
        добавить("simd.simd_bitselect(simd_short4,simd_short4,simd_short4)", "simd_short4", "simd.simd_bitselect as @Sendable (simd_short4, simd_short4, simd_short4) -> simd_short4", simd.simd_bitselect as @Sendable (simd_short4, simd_short4, simd_short4) -> simd_short4)
    }

    private mutating func часть1824() {
        добавить("simd.simd_bitselect(simd_short8,simd_short8,simd_short8)", "simd_short8", "simd.simd_bitselect as @Sendable (simd_short8, simd_short8, simd_short8) -> simd_short8", simd.simd_bitselect as @Sendable (simd_short8, simd_short8, simd_short8) -> simd_short8)
        добавить("simd.simd_bitselect(simd_uchar16,simd_uchar16,simd_char16)", "simd_uchar16", "simd.simd_bitselect as @Sendable (simd_uchar16, simd_uchar16, simd_char16) -> simd_uchar16", simd.simd_bitselect as @Sendable (simd_uchar16, simd_uchar16, simd_char16) -> simd_uchar16)
        добавить("simd.simd_bitselect(simd_uchar2,simd_uchar2,simd_char2)", "simd_uchar2", "simd.simd_bitselect as @Sendable (simd_uchar2, simd_uchar2, simd_char2) -> simd_uchar2", simd.simd_bitselect as @Sendable (simd_uchar2, simd_uchar2, simd_char2) -> simd_uchar2)
        добавить("simd.simd_bitselect(simd_uchar3,simd_uchar3,simd_char3)", "simd_uchar3", "simd.simd_bitselect as @Sendable (simd_uchar3, simd_uchar3, simd_char3) -> simd_uchar3", simd.simd_bitselect as @Sendable (simd_uchar3, simd_uchar3, simd_char3) -> simd_uchar3)
        добавить("simd.simd_bitselect(simd_uchar32,simd_uchar32,simd_char32)", "simd_uchar32", "simd.simd_bitselect as @Sendable (simd_uchar32, simd_uchar32, simd_char32) -> simd_uchar32", simd.simd_bitselect as @Sendable (simd_uchar32, simd_uchar32, simd_char32) -> simd_uchar32)
        добавить("simd.simd_bitselect(simd_uchar4,simd_uchar4,simd_char4)", "simd_uchar4", "simd.simd_bitselect as @Sendable (simd_uchar4, simd_uchar4, simd_char4) -> simd_uchar4", simd.simd_bitselect as @Sendable (simd_uchar4, simd_uchar4, simd_char4) -> simd_uchar4)
        добавить("simd.simd_bitselect(simd_uchar64,simd_uchar64,simd_char64)", "simd_uchar64", "simd.simd_bitselect as @Sendable (simd_uchar64, simd_uchar64, simd_char64) -> simd_uchar64", simd.simd_bitselect as @Sendable (simd_uchar64, simd_uchar64, simd_char64) -> simd_uchar64)
        добавить("simd.simd_bitselect(simd_uchar8,simd_uchar8,simd_char8)", "simd_uchar8", "simd.simd_bitselect as @Sendable (simd_uchar8, simd_uchar8, simd_char8) -> simd_uchar8", simd.simd_bitselect as @Sendable (simd_uchar8, simd_uchar8, simd_char8) -> simd_uchar8)
        добавить("simd.simd_bitselect(simd_uint16,simd_uint16,simd_int16)", "simd_uint16", "simd.simd_bitselect as @Sendable (simd_uint16, simd_uint16, simd_int16) -> simd_uint16", simd.simd_bitselect as @Sendable (simd_uint16, simd_uint16, simd_int16) -> simd_uint16)
        добавить("simd.simd_bitselect(simd_uint2,simd_uint2,simd_int2)", "simd_uint2", "simd.simd_bitselect as @Sendable (simd_uint2, simd_uint2, simd_int2) -> simd_uint2", simd.simd_bitselect as @Sendable (simd_uint2, simd_uint2, simd_int2) -> simd_uint2)
        добавить("simd.simd_bitselect(simd_uint3,simd_uint3,simd_int3)", "simd_uint3", "simd.simd_bitselect as @Sendable (simd_uint3, simd_uint3, simd_int3) -> simd_uint3", simd.simd_bitselect as @Sendable (simd_uint3, simd_uint3, simd_int3) -> simd_uint3)
        добавить("simd.simd_bitselect(simd_uint4,simd_uint4,simd_int4)", "simd_uint4", "simd.simd_bitselect as @Sendable (simd_uint4, simd_uint4, simd_int4) -> simd_uint4", simd.simd_bitselect as @Sendable (simd_uint4, simd_uint4, simd_int4) -> simd_uint4)
        добавить("simd.simd_bitselect(simd_uint8,simd_uint8,simd_int8)", "simd_uint8", "simd.simd_bitselect as @Sendable (simd_uint8, simd_uint8, simd_int8) -> simd_uint8", simd.simd_bitselect as @Sendable (simd_uint8, simd_uint8, simd_int8) -> simd_uint8)
        добавить("simd.simd_bitselect(simd_ulong2,simd_ulong2,simd_long2)", "simd_ulong2", "simd.simd_bitselect as @Sendable (simd_ulong2, simd_ulong2, simd_long2) -> simd_ulong2", simd.simd_bitselect as @Sendable (simd_ulong2, simd_ulong2, simd_long2) -> simd_ulong2)
        добавить("simd.simd_bitselect(simd_ulong3,simd_ulong3,simd_long3)", "simd_ulong3", "simd.simd_bitselect as @Sendable (simd_ulong3, simd_ulong3, simd_long3) -> simd_ulong3", simd.simd_bitselect as @Sendable (simd_ulong3, simd_ulong3, simd_long3) -> simd_ulong3)
        добавить("simd.simd_bitselect(simd_ulong4,simd_ulong4,simd_long4)", "simd_ulong4", "simd.simd_bitselect as @Sendable (simd_ulong4, simd_ulong4, simd_long4) -> simd_ulong4", simd.simd_bitselect as @Sendable (simd_ulong4, simd_ulong4, simd_long4) -> simd_ulong4)
        добавить("simd.simd_bitselect(simd_ulong8,simd_ulong8,simd_long8)", "simd_ulong8", "simd.simd_bitselect as @Sendable (simd_ulong8, simd_ulong8, simd_long8) -> simd_ulong8", simd.simd_bitselect as @Sendable (simd_ulong8, simd_ulong8, simd_long8) -> simd_ulong8)
        добавить("simd.simd_bitselect(simd_ushort16,simd_ushort16,simd_short16)", "simd_ushort16", "simd.simd_bitselect as @Sendable (simd_ushort16, simd_ushort16, simd_short16) -> simd_ushort16", simd.simd_bitselect as @Sendable (simd_ushort16, simd_ushort16, simd_short16) -> simd_ushort16)
        добавить("simd.simd_bitselect(simd_ushort2,simd_ushort2,simd_short2)", "simd_ushort2", "simd.simd_bitselect as @Sendable (simd_ushort2, simd_ushort2, simd_short2) -> simd_ushort2", simd.simd_bitselect as @Sendable (simd_ushort2, simd_ushort2, simd_short2) -> simd_ushort2)
        добавить("simd.simd_bitselect(simd_ushort3,simd_ushort3,simd_short3)", "simd_ushort3", "simd.simd_bitselect as @Sendable (simd_ushort3, simd_ushort3, simd_short3) -> simd_ushort3", simd.simd_bitselect as @Sendable (simd_ushort3, simd_ushort3, simd_short3) -> simd_ushort3)
        добавить("simd.simd_bitselect(simd_ushort32,simd_ushort32,simd_short32)", "simd_ushort32", "simd.simd_bitselect as @Sendable (simd_ushort32, simd_ushort32, simd_short32) -> simd_ushort32", simd.simd_bitselect as @Sendable (simd_ushort32, simd_ushort32, simd_short32) -> simd_ushort32)
        добавить("simd.simd_bitselect(simd_ushort4,simd_ushort4,simd_short4)", "simd_ushort4", "simd.simd_bitselect as @Sendable (simd_ushort4, simd_ushort4, simd_short4) -> simd_ushort4", simd.simd_bitselect as @Sendable (simd_ushort4, simd_ushort4, simd_short4) -> simd_ushort4)
        добавить("simd.simd_bitselect(simd_ushort8,simd_ushort8,simd_short8)", "simd_ushort8", "simd.simd_bitselect as @Sendable (simd_ushort8, simd_ushort8, simd_short8) -> simd_ushort8", simd.simd_bitselect as @Sendable (simd_ushort8, simd_ushort8, simd_short8) -> simd_ushort8)
        добавить("simd.simd_clamp(Double,Double,Double)", "Double", "simd.simd_clamp as @Sendable (Double, Double, Double) -> Double", simd.simd_clamp as @Sendable (Double, Double, Double) -> Double)
        добавить("simd.simd_clamp(Float,Float,Float)", "Float", "simd.simd_clamp as @Sendable (Float, Float, Float) -> Float", simd.simd_clamp as @Sendable (Float, Float, Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_clamp(Float16,Float16,Float16)", "Float16", "simd.simd_clamp as @Sendable (Float16, Float16, Float16) -> Float16", simd.simd_clamp as @Sendable (Float16, Float16, Float16) -> Float16)
        #endif
        добавить("simd.simd_clamp(simd_char16,simd_char16,simd_char16)", "simd_char16", "simd.simd_clamp as @Sendable (simd_char16, simd_char16, simd_char16) -> simd_char16", simd.simd_clamp as @Sendable (simd_char16, simd_char16, simd_char16) -> simd_char16)
        добавить("simd.simd_clamp(simd_char2,simd_char2,simd_char2)", "simd_char2", "simd.simd_clamp as @Sendable (simd_char2, simd_char2, simd_char2) -> simd_char2", simd.simd_clamp as @Sendable (simd_char2, simd_char2, simd_char2) -> simd_char2)
        добавить("simd.simd_clamp(simd_char3,simd_char3,simd_char3)", "simd_char3", "simd.simd_clamp as @Sendable (simd_char3, simd_char3, simd_char3) -> simd_char3", simd.simd_clamp as @Sendable (simd_char3, simd_char3, simd_char3) -> simd_char3)
        добавить("simd.simd_clamp(simd_char32,simd_char32,simd_char32)", "simd_char32", "simd.simd_clamp as @Sendable (simd_char32, simd_char32, simd_char32) -> simd_char32", simd.simd_clamp as @Sendable (simd_char32, simd_char32, simd_char32) -> simd_char32)
        добавить("simd.simd_clamp(simd_char4,simd_char4,simd_char4)", "simd_char4", "simd.simd_clamp as @Sendable (simd_char4, simd_char4, simd_char4) -> simd_char4", simd.simd_clamp as @Sendable (simd_char4, simd_char4, simd_char4) -> simd_char4)
        добавить("simd.simd_clamp(simd_char64,simd_char64,simd_char64)", "simd_char64", "simd.simd_clamp as @Sendable (simd_char64, simd_char64, simd_char64) -> simd_char64", simd.simd_clamp as @Sendable (simd_char64, simd_char64, simd_char64) -> simd_char64)
        добавить("simd.simd_clamp(simd_char8,simd_char8,simd_char8)", "simd_char8", "simd.simd_clamp as @Sendable (simd_char8, simd_char8, simd_char8) -> simd_char8", simd.simd_clamp as @Sendable (simd_char8, simd_char8, simd_char8) -> simd_char8)
        добавить("simd.simd_clamp(simd_double2,simd_double2,simd_double2)", "simd_double2", "simd.simd_clamp as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2", simd.simd_clamp as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2)
        добавить("simd.simd_clamp(simd_double3,simd_double3,simd_double3)", "simd_double3", "simd.simd_clamp as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3", simd.simd_clamp as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3)
        добавить("simd.simd_clamp(simd_double4,simd_double4,simd_double4)", "simd_double4", "simd.simd_clamp as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4", simd.simd_clamp as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4)
        добавить("simd.simd_clamp(simd_double8,simd_double8,simd_double8)", "simd_double8", "simd.simd_clamp as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8", simd.simd_clamp as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8)
        добавить("simd.simd_clamp(simd_float16,simd_float16,simd_float16)", "simd_float16", "simd.simd_clamp as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16", simd.simd_clamp as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16)
        добавить("simd.simd_clamp(simd_float2,simd_float2,simd_float2)", "simd_float2", "simd.simd_clamp as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2", simd.simd_clamp as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2)
        добавить("simd.simd_clamp(simd_float3,simd_float3,simd_float3)", "simd_float3", "simd.simd_clamp as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3", simd.simd_clamp as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3)
        добавить("simd.simd_clamp(simd_float4,simd_float4,simd_float4)", "simd_float4", "simd.simd_clamp as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4", simd.simd_clamp as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4)
        добавить("simd.simd_clamp(simd_float8,simd_float8,simd_float8)", "simd_float8", "simd.simd_clamp as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8", simd.simd_clamp as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_clamp(simd_half16,simd_half16,simd_half16)", "simd_half16", "simd.simd_clamp as @Sendable (simd_half16, simd_half16, simd_half16) -> simd_half16", simd.simd_clamp as @Sendable (simd_half16, simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_clamp(simd_half2,simd_half2,simd_half2)", "simd_half2", "simd.simd_clamp as @Sendable (simd_half2, simd_half2, simd_half2) -> simd_half2", simd.simd_clamp as @Sendable (simd_half2, simd_half2, simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_clamp(simd_half3,simd_half3,simd_half3)", "simd_half3", "simd.simd_clamp as @Sendable (simd_half3, simd_half3, simd_half3) -> simd_half3", simd.simd_clamp as @Sendable (simd_half3, simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_clamp(simd_half32,simd_half32,simd_half32)", "simd_half32", "simd.simd_clamp as @Sendable (simd_half32, simd_half32, simd_half32) -> simd_half32", simd.simd_clamp as @Sendable (simd_half32, simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_clamp(simd_half4,simd_half4,simd_half4)", "simd_half4", "simd.simd_clamp as @Sendable (simd_half4, simd_half4, simd_half4) -> simd_half4", simd.simd_clamp as @Sendable (simd_half4, simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_clamp(simd_half8,simd_half8,simd_half8)", "simd_half8", "simd.simd_clamp as @Sendable (simd_half8, simd_half8, simd_half8) -> simd_half8", simd.simd_clamp as @Sendable (simd_half8, simd_half8, simd_half8) -> simd_half8)
        #endif
    }

    private mutating func часть1872() {
        добавить("simd.simd_clamp(simd_int16,simd_int16,simd_int16)", "simd_int16", "simd.simd_clamp as @Sendable (simd_int16, simd_int16, simd_int16) -> simd_int16", simd.simd_clamp as @Sendable (simd_int16, simd_int16, simd_int16) -> simd_int16)
        добавить("simd.simd_clamp(simd_int2,simd_int2,simd_int2)", "simd_int2", "simd.simd_clamp as @Sendable (simd_int2, simd_int2, simd_int2) -> simd_int2", simd.simd_clamp as @Sendable (simd_int2, simd_int2, simd_int2) -> simd_int2)
        добавить("simd.simd_clamp(simd_int3,simd_int3,simd_int3)", "simd_int3", "simd.simd_clamp as @Sendable (simd_int3, simd_int3, simd_int3) -> simd_int3", simd.simd_clamp as @Sendable (simd_int3, simd_int3, simd_int3) -> simd_int3)
        добавить("simd.simd_clamp(simd_int4,simd_int4,simd_int4)", "simd_int4", "simd.simd_clamp as @Sendable (simd_int4, simd_int4, simd_int4) -> simd_int4", simd.simd_clamp as @Sendable (simd_int4, simd_int4, simd_int4) -> simd_int4)
        добавить("simd.simd_clamp(simd_int8,simd_int8,simd_int8)", "simd_int8", "simd.simd_clamp as @Sendable (simd_int8, simd_int8, simd_int8) -> simd_int8", simd.simd_clamp as @Sendable (simd_int8, simd_int8, simd_int8) -> simd_int8)
        добавить("simd.simd_clamp(simd_long2,simd_long2,simd_long2)", "simd_long2", "simd.simd_clamp as @Sendable (simd_long2, simd_long2, simd_long2) -> simd_long2", simd.simd_clamp as @Sendable (simd_long2, simd_long2, simd_long2) -> simd_long2)
        добавить("simd.simd_clamp(simd_long3,simd_long3,simd_long3)", "simd_long3", "simd.simd_clamp as @Sendable (simd_long3, simd_long3, simd_long3) -> simd_long3", simd.simd_clamp as @Sendable (simd_long3, simd_long3, simd_long3) -> simd_long3)
        добавить("simd.simd_clamp(simd_long4,simd_long4,simd_long4)", "simd_long4", "simd.simd_clamp as @Sendable (simd_long4, simd_long4, simd_long4) -> simd_long4", simd.simd_clamp as @Sendable (simd_long4, simd_long4, simd_long4) -> simd_long4)
        добавить("simd.simd_clamp(simd_long8,simd_long8,simd_long8)", "simd_long8", "simd.simd_clamp as @Sendable (simd_long8, simd_long8, simd_long8) -> simd_long8", simd.simd_clamp as @Sendable (simd_long8, simd_long8, simd_long8) -> simd_long8)
        добавить("simd.simd_clamp(simd_short16,simd_short16,simd_short16)", "simd_short16", "simd.simd_clamp as @Sendable (simd_short16, simd_short16, simd_short16) -> simd_short16", simd.simd_clamp as @Sendable (simd_short16, simd_short16, simd_short16) -> simd_short16)
        добавить("simd.simd_clamp(simd_short2,simd_short2,simd_short2)", "simd_short2", "simd.simd_clamp as @Sendable (simd_short2, simd_short2, simd_short2) -> simd_short2", simd.simd_clamp as @Sendable (simd_short2, simd_short2, simd_short2) -> simd_short2)
        добавить("simd.simd_clamp(simd_short3,simd_short3,simd_short3)", "simd_short3", "simd.simd_clamp as @Sendable (simd_short3, simd_short3, simd_short3) -> simd_short3", simd.simd_clamp as @Sendable (simd_short3, simd_short3, simd_short3) -> simd_short3)
        добавить("simd.simd_clamp(simd_short32,simd_short32,simd_short32)", "simd_short32", "simd.simd_clamp as @Sendable (simd_short32, simd_short32, simd_short32) -> simd_short32", simd.simd_clamp as @Sendable (simd_short32, simd_short32, simd_short32) -> simd_short32)
        добавить("simd.simd_clamp(simd_short4,simd_short4,simd_short4)", "simd_short4", "simd.simd_clamp as @Sendable (simd_short4, simd_short4, simd_short4) -> simd_short4", simd.simd_clamp as @Sendable (simd_short4, simd_short4, simd_short4) -> simd_short4)
        добавить("simd.simd_clamp(simd_short8,simd_short8,simd_short8)", "simd_short8", "simd.simd_clamp as @Sendable (simd_short8, simd_short8, simd_short8) -> simd_short8", simd.simd_clamp as @Sendable (simd_short8, simd_short8, simd_short8) -> simd_short8)
        добавить("simd.simd_clamp(simd_uchar16,simd_uchar16,simd_uchar16)", "simd_uchar16", "simd.simd_clamp as @Sendable (simd_uchar16, simd_uchar16, simd_uchar16) -> simd_uchar16", simd.simd_clamp as @Sendable (simd_uchar16, simd_uchar16, simd_uchar16) -> simd_uchar16)
        добавить("simd.simd_clamp(simd_uchar2,simd_uchar2,simd_uchar2)", "simd_uchar2", "simd.simd_clamp as @Sendable (simd_uchar2, simd_uchar2, simd_uchar2) -> simd_uchar2", simd.simd_clamp as @Sendable (simd_uchar2, simd_uchar2, simd_uchar2) -> simd_uchar2)
        добавить("simd.simd_clamp(simd_uchar3,simd_uchar3,simd_uchar3)", "simd_uchar3", "simd.simd_clamp as @Sendable (simd_uchar3, simd_uchar3, simd_uchar3) -> simd_uchar3", simd.simd_clamp as @Sendable (simd_uchar3, simd_uchar3, simd_uchar3) -> simd_uchar3)
        добавить("simd.simd_clamp(simd_uchar32,simd_uchar32,simd_uchar32)", "simd_uchar32", "simd.simd_clamp as @Sendable (simd_uchar32, simd_uchar32, simd_uchar32) -> simd_uchar32", simd.simd_clamp as @Sendable (simd_uchar32, simd_uchar32, simd_uchar32) -> simd_uchar32)
        добавить("simd.simd_clamp(simd_uchar4,simd_uchar4,simd_uchar4)", "simd_uchar4", "simd.simd_clamp as @Sendable (simd_uchar4, simd_uchar4, simd_uchar4) -> simd_uchar4", simd.simd_clamp as @Sendable (simd_uchar4, simd_uchar4, simd_uchar4) -> simd_uchar4)
        добавить("simd.simd_clamp(simd_uchar64,simd_uchar64,simd_uchar64)", "simd_uchar64", "simd.simd_clamp as @Sendable (simd_uchar64, simd_uchar64, simd_uchar64) -> simd_uchar64", simd.simd_clamp as @Sendable (simd_uchar64, simd_uchar64, simd_uchar64) -> simd_uchar64)
        добавить("simd.simd_clamp(simd_uchar8,simd_uchar8,simd_uchar8)", "simd_uchar8", "simd.simd_clamp as @Sendable (simd_uchar8, simd_uchar8, simd_uchar8) -> simd_uchar8", simd.simd_clamp as @Sendable (simd_uchar8, simd_uchar8, simd_uchar8) -> simd_uchar8)
        добавить("simd.simd_clamp(simd_uint16,simd_uint16,simd_uint16)", "simd_uint16", "simd.simd_clamp as @Sendable (simd_uint16, simd_uint16, simd_uint16) -> simd_uint16", simd.simd_clamp as @Sendable (simd_uint16, simd_uint16, simd_uint16) -> simd_uint16)
        добавить("simd.simd_clamp(simd_uint2,simd_uint2,simd_uint2)", "simd_uint2", "simd.simd_clamp as @Sendable (simd_uint2, simd_uint2, simd_uint2) -> simd_uint2", simd.simd_clamp as @Sendable (simd_uint2, simd_uint2, simd_uint2) -> simd_uint2)
        добавить("simd.simd_clamp(simd_uint3,simd_uint3,simd_uint3)", "simd_uint3", "simd.simd_clamp as @Sendable (simd_uint3, simd_uint3, simd_uint3) -> simd_uint3", simd.simd_clamp as @Sendable (simd_uint3, simd_uint3, simd_uint3) -> simd_uint3)
        добавить("simd.simd_clamp(simd_uint4,simd_uint4,simd_uint4)", "simd_uint4", "simd.simd_clamp as @Sendable (simd_uint4, simd_uint4, simd_uint4) -> simd_uint4", simd.simd_clamp as @Sendable (simd_uint4, simd_uint4, simd_uint4) -> simd_uint4)
        добавить("simd.simd_clamp(simd_uint8,simd_uint8,simd_uint8)", "simd_uint8", "simd.simd_clamp as @Sendable (simd_uint8, simd_uint8, simd_uint8) -> simd_uint8", simd.simd_clamp as @Sendable (simd_uint8, simd_uint8, simd_uint8) -> simd_uint8)
        добавить("simd.simd_clamp(simd_ulong2,simd_ulong2,simd_ulong2)", "simd_ulong2", "simd.simd_clamp as @Sendable (simd_ulong2, simd_ulong2, simd_ulong2) -> simd_ulong2", simd.simd_clamp as @Sendable (simd_ulong2, simd_ulong2, simd_ulong2) -> simd_ulong2)
        добавить("simd.simd_clamp(simd_ulong3,simd_ulong3,simd_ulong3)", "simd_ulong3", "simd.simd_clamp as @Sendable (simd_ulong3, simd_ulong3, simd_ulong3) -> simd_ulong3", simd.simd_clamp as @Sendable (simd_ulong3, simd_ulong3, simd_ulong3) -> simd_ulong3)
        добавить("simd.simd_clamp(simd_ulong4,simd_ulong4,simd_ulong4)", "simd_ulong4", "simd.simd_clamp as @Sendable (simd_ulong4, simd_ulong4, simd_ulong4) -> simd_ulong4", simd.simd_clamp as @Sendable (simd_ulong4, simd_ulong4, simd_ulong4) -> simd_ulong4)
        добавить("simd.simd_clamp(simd_ulong8,simd_ulong8,simd_ulong8)", "simd_ulong8", "simd.simd_clamp as @Sendable (simd_ulong8, simd_ulong8, simd_ulong8) -> simd_ulong8", simd.simd_clamp as @Sendable (simd_ulong8, simd_ulong8, simd_ulong8) -> simd_ulong8)
        добавить("simd.simd_clamp(simd_ushort16,simd_ushort16,simd_ushort16)", "simd_ushort16", "simd.simd_clamp as @Sendable (simd_ushort16, simd_ushort16, simd_ushort16) -> simd_ushort16", simd.simd_clamp as @Sendable (simd_ushort16, simd_ushort16, simd_ushort16) -> simd_ushort16)
        добавить("simd.simd_clamp(simd_ushort2,simd_ushort2,simd_ushort2)", "simd_ushort2", "simd.simd_clamp as @Sendable (simd_ushort2, simd_ushort2, simd_ushort2) -> simd_ushort2", simd.simd_clamp as @Sendable (simd_ushort2, simd_ushort2, simd_ushort2) -> simd_ushort2)
        добавить("simd.simd_clamp(simd_ushort3,simd_ushort3,simd_ushort3)", "simd_ushort3", "simd.simd_clamp as @Sendable (simd_ushort3, simd_ushort3, simd_ushort3) -> simd_ushort3", simd.simd_clamp as @Sendable (simd_ushort3, simd_ushort3, simd_ushort3) -> simd_ushort3)
        добавить("simd.simd_clamp(simd_ushort32,simd_ushort32,simd_ushort32)", "simd_ushort32", "simd.simd_clamp as @Sendable (simd_ushort32, simd_ushort32, simd_ushort32) -> simd_ushort32", simd.simd_clamp as @Sendable (simd_ushort32, simd_ushort32, simd_ushort32) -> simd_ushort32)
        добавить("simd.simd_clamp(simd_ushort4,simd_ushort4,simd_ushort4)", "simd_ushort4", "simd.simd_clamp as @Sendable (simd_ushort4, simd_ushort4, simd_ushort4) -> simd_ushort4", simd.simd_clamp as @Sendable (simd_ushort4, simd_ushort4, simd_ushort4) -> simd_ushort4)
        добавить("simd.simd_clamp(simd_ushort8,simd_ushort8,simd_ushort8)", "simd_ushort8", "simd.simd_clamp as @Sendable (simd_ushort8, simd_ushort8, simd_ushort8) -> simd_ushort8", simd.simd_clamp as @Sendable (simd_ushort8, simd_ushort8, simd_ushort8) -> simd_ushort8)
        добавить("simd.simd_equal(simd_char16,simd_char16)", "simd_bool", "simd.simd_equal as @Sendable (simd_char16, simd_char16) -> simd_bool", simd.simd_equal as @Sendable (simd_char16, simd_char16) -> simd_bool)
        добавить("simd.simd_equal(simd_char2,simd_char2)", "simd_bool", "simd.simd_equal as @Sendable (simd_char2, simd_char2) -> simd_bool", simd.simd_equal as @Sendable (simd_char2, simd_char2) -> simd_bool)
        добавить("simd.simd_equal(simd_char3,simd_char3)", "simd_bool", "simd.simd_equal as @Sendable (simd_char3, simd_char3) -> simd_bool", simd.simd_equal as @Sendable (simd_char3, simd_char3) -> simd_bool)
        добавить("simd.simd_equal(simd_char32,simd_char32)", "simd_bool", "simd.simd_equal as @Sendable (simd_char32, simd_char32) -> simd_bool", simd.simd_equal as @Sendable (simd_char32, simd_char32) -> simd_bool)
        добавить("simd.simd_equal(simd_char4,simd_char4)", "simd_bool", "simd.simd_equal as @Sendable (simd_char4, simd_char4) -> simd_bool", simd.simd_equal as @Sendable (simd_char4, simd_char4) -> simd_bool)
        добавить("simd.simd_equal(simd_char64,simd_char64)", "simd_bool", "simd.simd_equal as @Sendable (simd_char64, simd_char64) -> simd_bool", simd.simd_equal as @Sendable (simd_char64, simd_char64) -> simd_bool)
        добавить("simd.simd_equal(simd_char8,simd_char8)", "simd_bool", "simd.simd_equal as @Sendable (simd_char8, simd_char8) -> simd_bool", simd.simd_equal as @Sendable (simd_char8, simd_char8) -> simd_bool)
        добавить("simd.simd_equal(simd_double2,simd_double2)", "simd_bool", "simd.simd_equal as @Sendable (simd_double2, simd_double2) -> simd_bool", simd.simd_equal as @Sendable (simd_double2, simd_double2) -> simd_bool)
        добавить("simd.simd_equal(simd_double3,simd_double3)", "simd_bool", "simd.simd_equal as @Sendable (simd_double3, simd_double3) -> simd_bool", simd.simd_equal as @Sendable (simd_double3, simd_double3) -> simd_bool)
        добавить("simd.simd_equal(simd_double4,simd_double4)", "simd_bool", "simd.simd_equal as @Sendable (simd_double4, simd_double4) -> simd_bool", simd.simd_equal as @Sendable (simd_double4, simd_double4) -> simd_bool)
        добавить("simd.simd_equal(simd_double8,simd_double8)", "simd_bool", "simd.simd_equal as @Sendable (simd_double8, simd_double8) -> simd_bool", simd.simd_equal as @Sendable (simd_double8, simd_double8) -> simd_bool)
    }

    private mutating func часть1920() {
        добавить("simd.simd_equal(simd_float16,simd_float16)", "simd_bool", "simd.simd_equal as @Sendable (simd_float16, simd_float16) -> simd_bool", simd.simd_equal as @Sendable (simd_float16, simd_float16) -> simd_bool)
        добавить("simd.simd_equal(simd_float2,simd_float2)", "simd_bool", "simd.simd_equal as @Sendable (simd_float2, simd_float2) -> simd_bool", simd.simd_equal as @Sendable (simd_float2, simd_float2) -> simd_bool)
        добавить("simd.simd_equal(simd_float3,simd_float3)", "simd_bool", "simd.simd_equal as @Sendable (simd_float3, simd_float3) -> simd_bool", simd.simd_equal as @Sendable (simd_float3, simd_float3) -> simd_bool)
        добавить("simd.simd_equal(simd_float4,simd_float4)", "simd_bool", "simd.simd_equal as @Sendable (simd_float4, simd_float4) -> simd_bool", simd.simd_equal as @Sendable (simd_float4, simd_float4) -> simd_bool)
        добавить("simd.simd_equal(simd_float8,simd_float8)", "simd_bool", "simd.simd_equal as @Sendable (simd_float8, simd_float8) -> simd_bool", simd.simd_equal as @Sendable (simd_float8, simd_float8) -> simd_bool)
        #if arch(arm64)
        добавить("simd.simd_equal(simd_half16,simd_half16)", "simd_bool", "simd.simd_equal as @Sendable (simd_half16, simd_half16) -> simd_bool", simd.simd_equal as @Sendable (simd_half16, simd_half16) -> simd_bool)
        #endif
        #if arch(arm64)
        добавить("simd.simd_equal(simd_half2,simd_half2)", "simd_bool", "simd.simd_equal as @Sendable (simd_half2, simd_half2) -> simd_bool", simd.simd_equal as @Sendable (simd_half2, simd_half2) -> simd_bool)
        #endif
        #if arch(arm64)
        добавить("simd.simd_equal(simd_half3,simd_half3)", "simd_bool", "simd.simd_equal as @Sendable (simd_half3, simd_half3) -> simd_bool", simd.simd_equal as @Sendable (simd_half3, simd_half3) -> simd_bool)
        #endif
        #if arch(arm64)
        добавить("simd.simd_equal(simd_half32,simd_half32)", "simd_bool", "simd.simd_equal as @Sendable (simd_half32, simd_half32) -> simd_bool", simd.simd_equal as @Sendable (simd_half32, simd_half32) -> simd_bool)
        #endif
        #if arch(arm64)
        добавить("simd.simd_equal(simd_half4,simd_half4)", "simd_bool", "simd.simd_equal as @Sendable (simd_half4, simd_half4) -> simd_bool", simd.simd_equal as @Sendable (simd_half4, simd_half4) -> simd_bool)
        #endif
        #if arch(arm64)
        добавить("simd.simd_equal(simd_half8,simd_half8)", "simd_bool", "simd.simd_equal as @Sendable (simd_half8, simd_half8) -> simd_bool", simd.simd_equal as @Sendable (simd_half8, simd_half8) -> simd_bool)
        #endif
        добавить("simd.simd_equal(simd_int16,simd_int16)", "simd_bool", "simd.simd_equal as @Sendable (simd_int16, simd_int16) -> simd_bool", simd.simd_equal as @Sendable (simd_int16, simd_int16) -> simd_bool)
        добавить("simd.simd_equal(simd_int2,simd_int2)", "simd_bool", "simd.simd_equal as @Sendable (simd_int2, simd_int2) -> simd_bool", simd.simd_equal as @Sendable (simd_int2, simd_int2) -> simd_bool)
        добавить("simd.simd_equal(simd_int3,simd_int3)", "simd_bool", "simd.simd_equal as @Sendable (simd_int3, simd_int3) -> simd_bool", simd.simd_equal as @Sendable (simd_int3, simd_int3) -> simd_bool)
        добавить("simd.simd_equal(simd_int4,simd_int4)", "simd_bool", "simd.simd_equal as @Sendable (simd_int4, simd_int4) -> simd_bool", simd.simd_equal as @Sendable (simd_int4, simd_int4) -> simd_bool)
        добавить("simd.simd_equal(simd_int8,simd_int8)", "simd_bool", "simd.simd_equal as @Sendable (simd_int8, simd_int8) -> simd_bool", simd.simd_equal as @Sendable (simd_int8, simd_int8) -> simd_bool)
        добавить("simd.simd_equal(simd_long2,simd_long2)", "simd_bool", "simd.simd_equal as @Sendable (simd_long2, simd_long2) -> simd_bool", simd.simd_equal as @Sendable (simd_long2, simd_long2) -> simd_bool)
        добавить("simd.simd_equal(simd_long3,simd_long3)", "simd_bool", "simd.simd_equal as @Sendable (simd_long3, simd_long3) -> simd_bool", simd.simd_equal as @Sendable (simd_long3, simd_long3) -> simd_bool)
        добавить("simd.simd_equal(simd_long4,simd_long4)", "simd_bool", "simd.simd_equal as @Sendable (simd_long4, simd_long4) -> simd_bool", simd.simd_equal as @Sendable (simd_long4, simd_long4) -> simd_bool)
        добавить("simd.simd_equal(simd_long8,simd_long8)", "simd_bool", "simd.simd_equal as @Sendable (simd_long8, simd_long8) -> simd_bool", simd.simd_equal as @Sendable (simd_long8, simd_long8) -> simd_bool)
        добавить("simd.simd_equal(simd_short16,simd_short16)", "simd_bool", "simd.simd_equal as @Sendable (simd_short16, simd_short16) -> simd_bool", simd.simd_equal as @Sendable (simd_short16, simd_short16) -> simd_bool)
        добавить("simd.simd_equal(simd_short2,simd_short2)", "simd_bool", "simd.simd_equal as @Sendable (simd_short2, simd_short2) -> simd_bool", simd.simd_equal as @Sendable (simd_short2, simd_short2) -> simd_bool)
        добавить("simd.simd_equal(simd_short3,simd_short3)", "simd_bool", "simd.simd_equal as @Sendable (simd_short3, simd_short3) -> simd_bool", simd.simd_equal as @Sendable (simd_short3, simd_short3) -> simd_bool)
        добавить("simd.simd_equal(simd_short32,simd_short32)", "simd_bool", "simd.simd_equal as @Sendable (simd_short32, simd_short32) -> simd_bool", simd.simd_equal as @Sendable (simd_short32, simd_short32) -> simd_bool)
        добавить("simd.simd_equal(simd_short4,simd_short4)", "simd_bool", "simd.simd_equal as @Sendable (simd_short4, simd_short4) -> simd_bool", simd.simd_equal as @Sendable (simd_short4, simd_short4) -> simd_bool)
        добавить("simd.simd_equal(simd_short8,simd_short8)", "simd_bool", "simd.simd_equal as @Sendable (simd_short8, simd_short8) -> simd_bool", simd.simd_equal as @Sendable (simd_short8, simd_short8) -> simd_bool)
        добавить("simd.simd_equal(simd_uchar16,simd_uchar16)", "simd_bool", "simd.simd_equal as @Sendable (simd_uchar16, simd_uchar16) -> simd_bool", simd.simd_equal as @Sendable (simd_uchar16, simd_uchar16) -> simd_bool)
        добавить("simd.simd_equal(simd_uchar2,simd_uchar2)", "simd_bool", "simd.simd_equal as @Sendable (simd_uchar2, simd_uchar2) -> simd_bool", simd.simd_equal as @Sendable (simd_uchar2, simd_uchar2) -> simd_bool)
        добавить("simd.simd_equal(simd_uchar3,simd_uchar3)", "simd_bool", "simd.simd_equal as @Sendable (simd_uchar3, simd_uchar3) -> simd_bool", simd.simd_equal as @Sendable (simd_uchar3, simd_uchar3) -> simd_bool)
        добавить("simd.simd_equal(simd_uchar32,simd_uchar32)", "simd_bool", "simd.simd_equal as @Sendable (simd_uchar32, simd_uchar32) -> simd_bool", simd.simd_equal as @Sendable (simd_uchar32, simd_uchar32) -> simd_bool)
        добавить("simd.simd_equal(simd_uchar4,simd_uchar4)", "simd_bool", "simd.simd_equal as @Sendable (simd_uchar4, simd_uchar4) -> simd_bool", simd.simd_equal as @Sendable (simd_uchar4, simd_uchar4) -> simd_bool)
        добавить("simd.simd_equal(simd_uchar64,simd_uchar64)", "simd_bool", "simd.simd_equal as @Sendable (simd_uchar64, simd_uchar64) -> simd_bool", simd.simd_equal as @Sendable (simd_uchar64, simd_uchar64) -> simd_bool)
        добавить("simd.simd_equal(simd_uchar8,simd_uchar8)", "simd_bool", "simd.simd_equal as @Sendable (simd_uchar8, simd_uchar8) -> simd_bool", simd.simd_equal as @Sendable (simd_uchar8, simd_uchar8) -> simd_bool)
        добавить("simd.simd_equal(simd_uint16,simd_uint16)", "simd_bool", "simd.simd_equal as @Sendable (simd_uint16, simd_uint16) -> simd_bool", simd.simd_equal as @Sendable (simd_uint16, simd_uint16) -> simd_bool)
        добавить("simd.simd_equal(simd_uint2,simd_uint2)", "simd_bool", "simd.simd_equal as @Sendable (simd_uint2, simd_uint2) -> simd_bool", simd.simd_equal as @Sendable (simd_uint2, simd_uint2) -> simd_bool)
        добавить("simd.simd_equal(simd_uint3,simd_uint3)", "simd_bool", "simd.simd_equal as @Sendable (simd_uint3, simd_uint3) -> simd_bool", simd.simd_equal as @Sendable (simd_uint3, simd_uint3) -> simd_bool)
        добавить("simd.simd_equal(simd_uint4,simd_uint4)", "simd_bool", "simd.simd_equal as @Sendable (simd_uint4, simd_uint4) -> simd_bool", simd.simd_equal as @Sendable (simd_uint4, simd_uint4) -> simd_bool)
        добавить("simd.simd_equal(simd_uint8,simd_uint8)", "simd_bool", "simd.simd_equal as @Sendable (simd_uint8, simd_uint8) -> simd_bool", simd.simd_equal as @Sendable (simd_uint8, simd_uint8) -> simd_bool)
        добавить("simd.simd_equal(simd_ulong2,simd_ulong2)", "simd_bool", "simd.simd_equal as @Sendable (simd_ulong2, simd_ulong2) -> simd_bool", simd.simd_equal as @Sendable (simd_ulong2, simd_ulong2) -> simd_bool)
        добавить("simd.simd_equal(simd_ulong3,simd_ulong3)", "simd_bool", "simd.simd_equal as @Sendable (simd_ulong3, simd_ulong3) -> simd_bool", simd.simd_equal as @Sendable (simd_ulong3, simd_ulong3) -> simd_bool)
        добавить("simd.simd_equal(simd_ulong4,simd_ulong4)", "simd_bool", "simd.simd_equal as @Sendable (simd_ulong4, simd_ulong4) -> simd_bool", simd.simd_equal as @Sendable (simd_ulong4, simd_ulong4) -> simd_bool)
        добавить("simd.simd_equal(simd_ulong8,simd_ulong8)", "simd_bool", "simd.simd_equal as @Sendable (simd_ulong8, simd_ulong8) -> simd_bool", simd.simd_equal as @Sendable (simd_ulong8, simd_ulong8) -> simd_bool)
        добавить("simd.simd_equal(simd_ushort16,simd_ushort16)", "simd_bool", "simd.simd_equal as @Sendable (simd_ushort16, simd_ushort16) -> simd_bool", simd.simd_equal as @Sendable (simd_ushort16, simd_ushort16) -> simd_bool)
        добавить("simd.simd_equal(simd_ushort2,simd_ushort2)", "simd_bool", "simd.simd_equal as @Sendable (simd_ushort2, simd_ushort2) -> simd_bool", simd.simd_equal as @Sendable (simd_ushort2, simd_ushort2) -> simd_bool)
        добавить("simd.simd_equal(simd_ushort3,simd_ushort3)", "simd_bool", "simd.simd_equal as @Sendable (simd_ushort3, simd_ushort3) -> simd_bool", simd.simd_equal as @Sendable (simd_ushort3, simd_ushort3) -> simd_bool)
        добавить("simd.simd_equal(simd_ushort32,simd_ushort32)", "simd_bool", "simd.simd_equal as @Sendable (simd_ushort32, simd_ushort32) -> simd_bool", simd.simd_equal as @Sendable (simd_ushort32, simd_ushort32) -> simd_bool)
        добавить("simd.simd_equal(simd_ushort4,simd_ushort4)", "simd_bool", "simd.simd_equal as @Sendable (simd_ushort4, simd_ushort4) -> simd_bool", simd.simd_equal as @Sendable (simd_ushort4, simd_ushort4) -> simd_bool)
        добавить("simd.simd_equal(simd_ushort8,simd_ushort8)", "simd_bool", "simd.simd_equal as @Sendable (simd_ushort8, simd_ushort8) -> simd_bool", simd.simd_equal as @Sendable (simd_ushort8, simd_ushort8) -> simd_bool)
    }

    private mutating func часть1968() {
        добавить("simd.simd_fast_recip(Double)", "Double", "simd.simd_fast_recip as @Sendable (Double) -> Double", simd.simd_fast_recip as @Sendable (Double) -> Double)
        добавить("simd.simd_fast_recip(Float)", "Float", "simd.simd_fast_recip as @Sendable (Float) -> Float", simd.simd_fast_recip as @Sendable (Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_fast_recip(Float16)", "Float16", "simd.simd_fast_recip as @Sendable (Float16) -> Float16", simd.simd_fast_recip as @Sendable (Float16) -> Float16)
        #endif
        добавить("simd.simd_fast_recip(simd_double2)", "simd_double2", "simd.simd_fast_recip as @Sendable (simd_double2) -> simd_double2", simd.simd_fast_recip as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_fast_recip(simd_double3)", "simd_double3", "simd.simd_fast_recip as @Sendable (simd_double3) -> simd_double3", simd.simd_fast_recip as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_fast_recip(simd_double4)", "simd_double4", "simd.simd_fast_recip as @Sendable (simd_double4) -> simd_double4", simd.simd_fast_recip as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_fast_recip(simd_double8)", "simd_double8", "simd.simd_fast_recip as @Sendable (simd_double8) -> simd_double8", simd.simd_fast_recip as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_fast_recip(simd_float16)", "simd_float16", "simd.simd_fast_recip as @Sendable (simd_float16) -> simd_float16", simd.simd_fast_recip as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_fast_recip(simd_float2)", "simd_float2", "simd.simd_fast_recip as @Sendable (simd_float2) -> simd_float2", simd.simd_fast_recip as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_fast_recip(simd_float3)", "simd_float3", "simd.simd_fast_recip as @Sendable (simd_float3) -> simd_float3", simd.simd_fast_recip as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_fast_recip(simd_float4)", "simd_float4", "simd.simd_fast_recip as @Sendable (simd_float4) -> simd_float4", simd.simd_fast_recip as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_fast_recip(simd_float8)", "simd_float8", "simd.simd_fast_recip as @Sendable (simd_float8) -> simd_float8", simd.simd_fast_recip as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_fast_recip(simd_half16)", "simd_half16", "simd.simd_fast_recip as @Sendable (simd_half16) -> simd_half16", simd.simd_fast_recip as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_recip(simd_half2)", "simd_half2", "simd.simd_fast_recip as @Sendable (simd_half2) -> simd_half2", simd.simd_fast_recip as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_recip(simd_half3)", "simd_half3", "simd.simd_fast_recip as @Sendable (simd_half3) -> simd_half3", simd.simd_fast_recip as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_recip(simd_half32)", "simd_half32", "simd.simd_fast_recip as @Sendable (simd_half32) -> simd_half32", simd.simd_fast_recip as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_recip(simd_half4)", "simd_half4", "simd.simd_fast_recip as @Sendable (simd_half4) -> simd_half4", simd.simd_fast_recip as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_recip(simd_half8)", "simd_half8", "simd.simd_fast_recip as @Sendable (simd_half8) -> simd_half8", simd.simd_fast_recip as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_fast_rsqrt(Double)", "Double", "simd.simd_fast_rsqrt as @Sendable (Double) -> Double", simd.simd_fast_rsqrt as @Sendable (Double) -> Double)
        добавить("simd.simd_fast_rsqrt(Float)", "Float", "simd.simd_fast_rsqrt as @Sendable (Float) -> Float", simd.simd_fast_rsqrt as @Sendable (Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_fast_rsqrt(Float16)", "Float16", "simd.simd_fast_rsqrt as @Sendable (Float16) -> Float16", simd.simd_fast_rsqrt as @Sendable (Float16) -> Float16)
        #endif
        добавить("simd.simd_fast_rsqrt(simd_double2)", "simd_double2", "simd.simd_fast_rsqrt as @Sendable (simd_double2) -> simd_double2", simd.simd_fast_rsqrt as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_fast_rsqrt(simd_double3)", "simd_double3", "simd.simd_fast_rsqrt as @Sendable (simd_double3) -> simd_double3", simd.simd_fast_rsqrt as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_fast_rsqrt(simd_double4)", "simd_double4", "simd.simd_fast_rsqrt as @Sendable (simd_double4) -> simd_double4", simd.simd_fast_rsqrt as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_fast_rsqrt(simd_double8)", "simd_double8", "simd.simd_fast_rsqrt as @Sendable (simd_double8) -> simd_double8", simd.simd_fast_rsqrt as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_fast_rsqrt(simd_float16)", "simd_float16", "simd.simd_fast_rsqrt as @Sendable (simd_float16) -> simd_float16", simd.simd_fast_rsqrt as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_fast_rsqrt(simd_float2)", "simd_float2", "simd.simd_fast_rsqrt as @Sendable (simd_float2) -> simd_float2", simd.simd_fast_rsqrt as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_fast_rsqrt(simd_float3)", "simd_float3", "simd.simd_fast_rsqrt as @Sendable (simd_float3) -> simd_float3", simd.simd_fast_rsqrt as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_fast_rsqrt(simd_float4)", "simd_float4", "simd.simd_fast_rsqrt as @Sendable (simd_float4) -> simd_float4", simd.simd_fast_rsqrt as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_fast_rsqrt(simd_float8)", "simd_float8", "simd.simd_fast_rsqrt as @Sendable (simd_float8) -> simd_float8", simd.simd_fast_rsqrt as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_fast_rsqrt(simd_half16)", "simd_half16", "simd.simd_fast_rsqrt as @Sendable (simd_half16) -> simd_half16", simd.simd_fast_rsqrt as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_rsqrt(simd_half2)", "simd_half2", "simd.simd_fast_rsqrt as @Sendable (simd_half2) -> simd_half2", simd.simd_fast_rsqrt as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_rsqrt(simd_half3)", "simd_half3", "simd.simd_fast_rsqrt as @Sendable (simd_half3) -> simd_half3", simd.simd_fast_rsqrt as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_rsqrt(simd_half32)", "simd_half32", "simd.simd_fast_rsqrt as @Sendable (simd_half32) -> simd_half32", simd.simd_fast_rsqrt as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_rsqrt(simd_half4)", "simd_half4", "simd.simd_fast_rsqrt as @Sendable (simd_half4) -> simd_half4", simd.simd_fast_rsqrt as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fast_rsqrt(simd_half8)", "simd_half8", "simd.simd_fast_rsqrt as @Sendable (simd_half8) -> simd_half8", simd.simd_fast_rsqrt as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_fract(Double)", "Double", "simd.simd_fract as @Sendable (Double) -> Double", simd.simd_fract as @Sendable (Double) -> Double)
        добавить("simd.simd_fract(Float)", "Float", "simd.simd_fract as @Sendable (Float) -> Float", simd.simd_fract as @Sendable (Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_fract(Float16)", "Float16", "simd.simd_fract as @Sendable (Float16) -> Float16", simd.simd_fract as @Sendable (Float16) -> Float16)
        #endif
        добавить("simd.simd_fract(simd_double2)", "simd_double2", "simd.simd_fract as @Sendable (simd_double2) -> simd_double2", simd.simd_fract as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_fract(simd_double3)", "simd_double3", "simd.simd_fract as @Sendable (simd_double3) -> simd_double3", simd.simd_fract as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_fract(simd_double4)", "simd_double4", "simd.simd_fract as @Sendable (simd_double4) -> simd_double4", simd.simd_fract as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_fract(simd_double8)", "simd_double8", "simd.simd_fract as @Sendable (simd_double8) -> simd_double8", simd.simd_fract as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_fract(simd_float16)", "simd_float16", "simd.simd_fract as @Sendable (simd_float16) -> simd_float16", simd.simd_fract as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_fract(simd_float2)", "simd_float2", "simd.simd_fract as @Sendable (simd_float2) -> simd_float2", simd.simd_fract as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_fract(simd_float3)", "simd_float3", "simd.simd_fract as @Sendable (simd_float3) -> simd_float3", simd.simd_fract as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_fract(simd_float4)", "simd_float4", "simd.simd_fract as @Sendable (simd_float4) -> simd_float4", simd.simd_fract as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_fract(simd_float8)", "simd_float8", "simd.simd_fract as @Sendable (simd_float8) -> simd_float8", simd.simd_fract as @Sendable (simd_float8) -> simd_float8)
    }

    private mutating func часть2016() {
        #if arch(arm64)
        добавить("simd.simd_fract(simd_half16)", "simd_half16", "simd.simd_fract as @Sendable (simd_half16) -> simd_half16", simd.simd_fract as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fract(simd_half2)", "simd_half2", "simd.simd_fract as @Sendable (simd_half2) -> simd_half2", simd.simd_fract as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fract(simd_half3)", "simd_half3", "simd.simd_fract as @Sendable (simd_half3) -> simd_half3", simd.simd_fract as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fract(simd_half32)", "simd_half32", "simd.simd_fract as @Sendable (simd_half32) -> simd_half32", simd.simd_fract as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fract(simd_half4)", "simd_half4", "simd.simd_fract as @Sendable (simd_half4) -> simd_half4", simd.simd_fract as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_fract(simd_half8)", "simd_half8", "simd.simd_fract as @Sendable (simd_half8) -> simd_half8", simd.simd_fract as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_make_char16(CChar)", "simd_char16", "simd.simd_make_char16 as @Sendable (CChar) -> simd_char16", simd.simd_make_char16 as @Sendable (CChar) -> simd_char16)
        добавить("simd.simd_make_char16(simd_char16)", "simd_char16", "simd.simd_make_char16 as @Sendable (simd_char16) -> simd_char16", simd.simd_make_char16 as @Sendable (simd_char16) -> simd_char16)
        добавить("simd.simd_make_char16(simd_char2)", "simd_char16", "simd.simd_make_char16 as @Sendable (simd_char2) -> simd_char16", simd.simd_make_char16 as @Sendable (simd_char2) -> simd_char16)
        добавить("simd.simd_make_char16(simd_char3)", "simd_char16", "simd.simd_make_char16 as @Sendable (simd_char3) -> simd_char16", simd.simd_make_char16 as @Sendable (simd_char3) -> simd_char16)
        добавить("simd.simd_make_char16(simd_char32)", "simd_char16", "simd.simd_make_char16 as @Sendable (simd_char32) -> simd_char16", simd.simd_make_char16 as @Sendable (simd_char32) -> simd_char16)
        добавить("simd.simd_make_char16(simd_char4)", "simd_char16", "simd.simd_make_char16 as @Sendable (simd_char4) -> simd_char16", simd.simd_make_char16 as @Sendable (simd_char4) -> simd_char16)
        добавить("simd.simd_make_char16(simd_char64)", "simd_char16", "simd.simd_make_char16 as @Sendable (simd_char64) -> simd_char16", simd.simd_make_char16 as @Sendable (simd_char64) -> simd_char16)
        добавить("simd.simd_make_char16(simd_char8)", "simd_char16", "simd.simd_make_char16 as @Sendable (simd_char8) -> simd_char16", simd.simd_make_char16 as @Sendable (simd_char8) -> simd_char16)
        добавить("simd.simd_make_char16(simd_char8,simd_char8)", "simd_char16", "simd.simd_make_char16 as @Sendable (simd_char8, simd_char8) -> simd_char16", simd.simd_make_char16 as @Sendable (simd_char8, simd_char8) -> simd_char16)
        добавить("simd.simd_make_char2(CChar)", "simd_char2", "simd.simd_make_char2 as @Sendable (CChar) -> simd_char2", simd.simd_make_char2 as @Sendable (CChar) -> simd_char2)
        добавить("simd.simd_make_char2(CChar,CChar)", "simd_char2", "simd.simd_make_char2 as @Sendable (CChar, CChar) -> simd_char2", simd.simd_make_char2 as @Sendable (CChar, CChar) -> simd_char2)
        добавить("simd.simd_make_char2(simd_char16)", "simd_char2", "simd.simd_make_char2 as @Sendable (simd_char16) -> simd_char2", simd.simd_make_char2 as @Sendable (simd_char16) -> simd_char2)
        добавить("simd.simd_make_char2(simd_char2)", "simd_char2", "simd.simd_make_char2 as @Sendable (simd_char2) -> simd_char2", simd.simd_make_char2 as @Sendable (simd_char2) -> simd_char2)
        добавить("simd.simd_make_char2(simd_char3)", "simd_char2", "simd.simd_make_char2 as @Sendable (simd_char3) -> simd_char2", simd.simd_make_char2 as @Sendable (simd_char3) -> simd_char2)
        добавить("simd.simd_make_char2(simd_char32)", "simd_char2", "simd.simd_make_char2 as @Sendable (simd_char32) -> simd_char2", simd.simd_make_char2 as @Sendable (simd_char32) -> simd_char2)
        добавить("simd.simd_make_char2(simd_char4)", "simd_char2", "simd.simd_make_char2 as @Sendable (simd_char4) -> simd_char2", simd.simd_make_char2 as @Sendable (simd_char4) -> simd_char2)
        добавить("simd.simd_make_char2(simd_char64)", "simd_char2", "simd.simd_make_char2 as @Sendable (simd_char64) -> simd_char2", simd.simd_make_char2 as @Sendable (simd_char64) -> simd_char2)
        добавить("simd.simd_make_char2(simd_char8)", "simd_char2", "simd.simd_make_char2 as @Sendable (simd_char8) -> simd_char2", simd.simd_make_char2 as @Sendable (simd_char8) -> simd_char2)
        добавить("simd.simd_make_char3(CChar)", "simd_char3", "simd.simd_make_char3 as @Sendable (CChar) -> simd_char3", simd.simd_make_char3 as @Sendable (CChar) -> simd_char3)
        добавить("simd.simd_make_char3(CChar,CChar,CChar)", "simd_char3", "simd.simd_make_char3 as @Sendable (CChar, CChar, CChar) -> simd_char3", simd.simd_make_char3 as @Sendable (CChar, CChar, CChar) -> simd_char3)
        добавить("simd.simd_make_char3(CChar,simd_char2)", "simd_char3", "simd.simd_make_char3 as @Sendable (CChar, simd_char2) -> simd_char3", simd.simd_make_char3 as @Sendable (CChar, simd_char2) -> simd_char3)
        добавить("simd.simd_make_char3(simd_char16)", "simd_char3", "simd.simd_make_char3 as @Sendable (simd_char16) -> simd_char3", simd.simd_make_char3 as @Sendable (simd_char16) -> simd_char3)
        добавить("simd.simd_make_char3(simd_char2)", "simd_char3", "simd.simd_make_char3 as @Sendable (simd_char2) -> simd_char3", simd.simd_make_char3 as @Sendable (simd_char2) -> simd_char3)
        добавить("simd.simd_make_char3(simd_char2,CChar)", "simd_char3", "simd.simd_make_char3 as @Sendable (simd_char2, CChar) -> simd_char3", simd.simd_make_char3 as @Sendable (simd_char2, CChar) -> simd_char3)
        добавить("simd.simd_make_char3(simd_char3)", "simd_char3", "simd.simd_make_char3 as @Sendable (simd_char3) -> simd_char3", simd.simd_make_char3 as @Sendable (simd_char3) -> simd_char3)
        добавить("simd.simd_make_char3(simd_char32)", "simd_char3", "simd.simd_make_char3 as @Sendable (simd_char32) -> simd_char3", simd.simd_make_char3 as @Sendable (simd_char32) -> simd_char3)
        добавить("simd.simd_make_char3(simd_char4)", "simd_char3", "simd.simd_make_char3 as @Sendable (simd_char4) -> simd_char3", simd.simd_make_char3 as @Sendable (simd_char4) -> simd_char3)
        добавить("simd.simd_make_char3(simd_char64)", "simd_char3", "simd.simd_make_char3 as @Sendable (simd_char64) -> simd_char3", simd.simd_make_char3 as @Sendable (simd_char64) -> simd_char3)
        добавить("simd.simd_make_char3(simd_char8)", "simd_char3", "simd.simd_make_char3 as @Sendable (simd_char8) -> simd_char3", simd.simd_make_char3 as @Sendable (simd_char8) -> simd_char3)
        добавить("simd.simd_make_char32(CChar)", "simd_char32", "simd.simd_make_char32 as @Sendable (CChar) -> simd_char32", simd.simd_make_char32 as @Sendable (CChar) -> simd_char32)
        добавить("simd.simd_make_char32(simd_char16)", "simd_char32", "simd.simd_make_char32 as @Sendable (simd_char16) -> simd_char32", simd.simd_make_char32 as @Sendable (simd_char16) -> simd_char32)
        добавить("simd.simd_make_char32(simd_char16,simd_char16)", "simd_char32", "simd.simd_make_char32 as @Sendable (simd_char16, simd_char16) -> simd_char32", simd.simd_make_char32 as @Sendable (simd_char16, simd_char16) -> simd_char32)
        добавить("simd.simd_make_char32(simd_char2)", "simd_char32", "simd.simd_make_char32 as @Sendable (simd_char2) -> simd_char32", simd.simd_make_char32 as @Sendable (simd_char2) -> simd_char32)
        добавить("simd.simd_make_char32(simd_char3)", "simd_char32", "simd.simd_make_char32 as @Sendable (simd_char3) -> simd_char32", simd.simd_make_char32 as @Sendable (simd_char3) -> simd_char32)
        добавить("simd.simd_make_char32(simd_char32)", "simd_char32", "simd.simd_make_char32 as @Sendable (simd_char32) -> simd_char32", simd.simd_make_char32 as @Sendable (simd_char32) -> simd_char32)
        добавить("simd.simd_make_char32(simd_char4)", "simd_char32", "simd.simd_make_char32 as @Sendable (simd_char4) -> simd_char32", simd.simd_make_char32 as @Sendable (simd_char4) -> simd_char32)
        добавить("simd.simd_make_char32(simd_char64)", "simd_char32", "simd.simd_make_char32 as @Sendable (simd_char64) -> simd_char32", simd.simd_make_char32 as @Sendable (simd_char64) -> simd_char32)
        добавить("simd.simd_make_char32(simd_char8)", "simd_char32", "simd.simd_make_char32 as @Sendable (simd_char8) -> simd_char32", simd.simd_make_char32 as @Sendable (simd_char8) -> simd_char32)
        добавить("simd.simd_make_char4(CChar)", "simd_char4", "simd.simd_make_char4 as @Sendable (CChar) -> simd_char4", simd.simd_make_char4 as @Sendable (CChar) -> simd_char4)
        добавить("simd.simd_make_char4(CChar,CChar,CChar,CChar)", "simd_char4", "simd.simd_make_char4 as @Sendable (CChar, CChar, CChar, CChar) -> simd_char4", simd.simd_make_char4 as @Sendable (CChar, CChar, CChar, CChar) -> simd_char4)
        добавить("simd.simd_make_char4(CChar,CChar,simd_char2)", "simd_char4", "simd.simd_make_char4 as @Sendable (CChar, CChar, simd_char2) -> simd_char4", simd.simd_make_char4 as @Sendable (CChar, CChar, simd_char2) -> simd_char4)
        добавить("simd.simd_make_char4(CChar,simd_char2,CChar)", "simd_char4", "simd.simd_make_char4 as @Sendable (CChar, simd_char2, CChar) -> simd_char4", simd.simd_make_char4 as @Sendable (CChar, simd_char2, CChar) -> simd_char4)
    }

    private mutating func часть2064() {
        добавить("simd.simd_make_char4(CChar,simd_char3)", "simd_char4", "simd.simd_make_char4 as @Sendable (CChar, simd_char3) -> simd_char4", simd.simd_make_char4 as @Sendable (CChar, simd_char3) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char16)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char16) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char16) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char2)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char2) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char2) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char2,CChar,CChar)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char2, CChar, CChar) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char2, CChar, CChar) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char2,simd_char2)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char2, simd_char2) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char2, simd_char2) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char3)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char3) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char3) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char3,CChar)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char3, CChar) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char3, CChar) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char32)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char32) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char32) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char4)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char4) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char4) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char64)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char64) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char64) -> simd_char4)
        добавить("simd.simd_make_char4(simd_char8)", "simd_char4", "simd.simd_make_char4 as @Sendable (simd_char8) -> simd_char4", simd.simd_make_char4 as @Sendable (simd_char8) -> simd_char4)
        добавить("simd.simd_make_char64(CChar)", "simd_char64", "simd.simd_make_char64 as @Sendable (CChar) -> simd_char64", simd.simd_make_char64 as @Sendable (CChar) -> simd_char64)
        добавить("simd.simd_make_char64(simd_char16)", "simd_char64", "simd.simd_make_char64 as @Sendable (simd_char16) -> simd_char64", simd.simd_make_char64 as @Sendable (simd_char16) -> simd_char64)
        добавить("simd.simd_make_char64(simd_char2)", "simd_char64", "simd.simd_make_char64 as @Sendable (simd_char2) -> simd_char64", simd.simd_make_char64 as @Sendable (simd_char2) -> simd_char64)
        добавить("simd.simd_make_char64(simd_char3)", "simd_char64", "simd.simd_make_char64 as @Sendable (simd_char3) -> simd_char64", simd.simd_make_char64 as @Sendable (simd_char3) -> simd_char64)
        добавить("simd.simd_make_char64(simd_char32)", "simd_char64", "simd.simd_make_char64 as @Sendable (simd_char32) -> simd_char64", simd.simd_make_char64 as @Sendable (simd_char32) -> simd_char64)
        добавить("simd.simd_make_char64(simd_char32,simd_char32)", "simd_char64", "simd.simd_make_char64 as @Sendable (simd_char32, simd_char32) -> simd_char64", simd.simd_make_char64 as @Sendable (simd_char32, simd_char32) -> simd_char64)
        добавить("simd.simd_make_char64(simd_char4)", "simd_char64", "simd.simd_make_char64 as @Sendable (simd_char4) -> simd_char64", simd.simd_make_char64 as @Sendable (simd_char4) -> simd_char64)
        добавить("simd.simd_make_char64(simd_char64)", "simd_char64", "simd.simd_make_char64 as @Sendable (simd_char64) -> simd_char64", simd.simd_make_char64 as @Sendable (simd_char64) -> simd_char64)
        добавить("simd.simd_make_char64(simd_char8)", "simd_char64", "simd.simd_make_char64 as @Sendable (simd_char8) -> simd_char64", simd.simd_make_char64 as @Sendable (simd_char8) -> simd_char64)
        добавить("simd.simd_make_char8(CChar)", "simd_char8", "simd.simd_make_char8 as @Sendable (CChar) -> simd_char8", simd.simd_make_char8 as @Sendable (CChar) -> simd_char8)
        добавить("simd.simd_make_char8(simd_char16)", "simd_char8", "simd.simd_make_char8 as @Sendable (simd_char16) -> simd_char8", simd.simd_make_char8 as @Sendable (simd_char16) -> simd_char8)
        добавить("simd.simd_make_char8(simd_char2)", "simd_char8", "simd.simd_make_char8 as @Sendable (simd_char2) -> simd_char8", simd.simd_make_char8 as @Sendable (simd_char2) -> simd_char8)
        добавить("simd.simd_make_char8(simd_char3)", "simd_char8", "simd.simd_make_char8 as @Sendable (simd_char3) -> simd_char8", simd.simd_make_char8 as @Sendable (simd_char3) -> simd_char8)
        добавить("simd.simd_make_char8(simd_char32)", "simd_char8", "simd.simd_make_char8 as @Sendable (simd_char32) -> simd_char8", simd.simd_make_char8 as @Sendable (simd_char32) -> simd_char8)
        добавить("simd.simd_make_char8(simd_char4)", "simd_char8", "simd.simd_make_char8 as @Sendable (simd_char4) -> simd_char8", simd.simd_make_char8 as @Sendable (simd_char4) -> simd_char8)
        добавить("simd.simd_make_char8(simd_char4,simd_char4)", "simd_char8", "simd.simd_make_char8 as @Sendable (simd_char4, simd_char4) -> simd_char8", simd.simd_make_char8 as @Sendable (simd_char4, simd_char4) -> simd_char8)
        добавить("simd.simd_make_char8(simd_char64)", "simd_char8", "simd.simd_make_char8 as @Sendable (simd_char64) -> simd_char8", simd.simd_make_char8 as @Sendable (simd_char64) -> simd_char8)
        добавить("simd.simd_make_char8(simd_char8)", "simd_char8", "simd.simd_make_char8 as @Sendable (simd_char8) -> simd_char8", simd.simd_make_char8 as @Sendable (simd_char8) -> simd_char8)
        добавить("simd.simd_make_double2(Double)", "simd_double2", "simd.simd_make_double2 as @Sendable (Double) -> simd_double2", simd.simd_make_double2 as @Sendable (Double) -> simd_double2)
        добавить("simd.simd_make_double2(Double,Double)", "simd_double2", "simd.simd_make_double2 as @Sendable (Double, Double) -> simd_double2", simd.simd_make_double2 as @Sendable (Double, Double) -> simd_double2)
        добавить("simd.simd_make_double2(simd_double2)", "simd_double2", "simd.simd_make_double2 as @Sendable (simd_double2) -> simd_double2", simd.simd_make_double2 as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_make_double2(simd_double3)", "simd_double2", "simd.simd_make_double2 as @Sendable (simd_double3) -> simd_double2", simd.simd_make_double2 as @Sendable (simd_double3) -> simd_double2)
        добавить("simd.simd_make_double2(simd_double4)", "simd_double2", "simd.simd_make_double2 as @Sendable (simd_double4) -> simd_double2", simd.simd_make_double2 as @Sendable (simd_double4) -> simd_double2)
        добавить("simd.simd_make_double2(simd_double8)", "simd_double2", "simd.simd_make_double2 as @Sendable (simd_double8) -> simd_double2", simd.simd_make_double2 as @Sendable (simd_double8) -> simd_double2)
        добавить("simd.simd_make_double3(Double)", "simd_double3", "simd.simd_make_double3 as @Sendable (Double) -> simd_double3", simd.simd_make_double3 as @Sendable (Double) -> simd_double3)
        добавить("simd.simd_make_double3(Double,Double,Double)", "simd_double3", "simd.simd_make_double3 as @Sendable (Double, Double, Double) -> simd_double3", simd.simd_make_double3 as @Sendable (Double, Double, Double) -> simd_double3)
        добавить("simd.simd_make_double3(Double,simd_double2)", "simd_double3", "simd.simd_make_double3 as @Sendable (Double, simd_double2) -> simd_double3", simd.simd_make_double3 as @Sendable (Double, simd_double2) -> simd_double3)
        добавить("simd.simd_make_double3(simd_double2)", "simd_double3", "simd.simd_make_double3 as @Sendable (simd_double2) -> simd_double3", simd.simd_make_double3 as @Sendable (simd_double2) -> simd_double3)
        добавить("simd.simd_make_double3(simd_double2,Double)", "simd_double3", "simd.simd_make_double3 as @Sendable (simd_double2, Double) -> simd_double3", simd.simd_make_double3 as @Sendable (simd_double2, Double) -> simd_double3)
        добавить("simd.simd_make_double3(simd_double3)", "simd_double3", "simd.simd_make_double3 as @Sendable (simd_double3) -> simd_double3", simd.simd_make_double3 as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_make_double3(simd_double4)", "simd_double3", "simd.simd_make_double3 as @Sendable (simd_double4) -> simd_double3", simd.simd_make_double3 as @Sendable (simd_double4) -> simd_double3)
        добавить("simd.simd_make_double3(simd_double8)", "simd_double3", "simd.simd_make_double3 as @Sendable (simd_double8) -> simd_double3", simd.simd_make_double3 as @Sendable (simd_double8) -> simd_double3)
        добавить("simd.simd_make_double4(Double)", "simd_double4", "simd.simd_make_double4 as @Sendable (Double) -> simd_double4", simd.simd_make_double4 as @Sendable (Double) -> simd_double4)
        добавить("simd.simd_make_double4(Double,Double,Double,Double)", "simd_double4", "simd.simd_make_double4 as @Sendable (Double, Double, Double, Double) -> simd_double4", simd.simd_make_double4 as @Sendable (Double, Double, Double, Double) -> simd_double4)
        добавить("simd.simd_make_double4(Double,Double,simd_double2)", "simd_double4", "simd.simd_make_double4 as @Sendable (Double, Double, simd_double2) -> simd_double4", simd.simd_make_double4 as @Sendable (Double, Double, simd_double2) -> simd_double4)
        добавить("simd.simd_make_double4(Double,simd_double2,Double)", "simd_double4", "simd.simd_make_double4 as @Sendable (Double, simd_double2, Double) -> simd_double4", simd.simd_make_double4 as @Sendable (Double, simd_double2, Double) -> simd_double4)
        добавить("simd.simd_make_double4(Double,simd_double3)", "simd_double4", "simd.simd_make_double4 as @Sendable (Double, simd_double3) -> simd_double4", simd.simd_make_double4 as @Sendable (Double, simd_double3) -> simd_double4)
    }

    private mutating func часть2112() {
        добавить("simd.simd_make_double4(simd_double2)", "simd_double4", "simd.simd_make_double4 as @Sendable (simd_double2) -> simd_double4", simd.simd_make_double4 as @Sendable (simd_double2) -> simd_double4)
        добавить("simd.simd_make_double4(simd_double2,Double,Double)", "simd_double4", "simd.simd_make_double4 as @Sendable (simd_double2, Double, Double) -> simd_double4", simd.simd_make_double4 as @Sendable (simd_double2, Double, Double) -> simd_double4)
        добавить("simd.simd_make_double4(simd_double2,simd_double2)", "simd_double4", "simd.simd_make_double4 as @Sendable (simd_double2, simd_double2) -> simd_double4", simd.simd_make_double4 as @Sendable (simd_double2, simd_double2) -> simd_double4)
        добавить("simd.simd_make_double4(simd_double3)", "simd_double4", "simd.simd_make_double4 as @Sendable (simd_double3) -> simd_double4", simd.simd_make_double4 as @Sendable (simd_double3) -> simd_double4)
        добавить("simd.simd_make_double4(simd_double3,Double)", "simd_double4", "simd.simd_make_double4 as @Sendable (simd_double3, Double) -> simd_double4", simd.simd_make_double4 as @Sendable (simd_double3, Double) -> simd_double4)
        добавить("simd.simd_make_double4(simd_double4)", "simd_double4", "simd.simd_make_double4 as @Sendable (simd_double4) -> simd_double4", simd.simd_make_double4 as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_make_double4(simd_double8)", "simd_double4", "simd.simd_make_double4 as @Sendable (simd_double8) -> simd_double4", simd.simd_make_double4 as @Sendable (simd_double8) -> simd_double4)
        добавить("simd.simd_make_double8(Double)", "simd_double8", "simd.simd_make_double8 as @Sendable (Double) -> simd_double8", simd.simd_make_double8 as @Sendable (Double) -> simd_double8)
        добавить("simd.simd_make_double8(simd_double2)", "simd_double8", "simd.simd_make_double8 as @Sendable (simd_double2) -> simd_double8", simd.simd_make_double8 as @Sendable (simd_double2) -> simd_double8)
        добавить("simd.simd_make_double8(simd_double3)", "simd_double8", "simd.simd_make_double8 as @Sendable (simd_double3) -> simd_double8", simd.simd_make_double8 as @Sendable (simd_double3) -> simd_double8)
        добавить("simd.simd_make_double8(simd_double4)", "simd_double8", "simd.simd_make_double8 as @Sendable (simd_double4) -> simd_double8", simd.simd_make_double8 as @Sendable (simd_double4) -> simd_double8)
        добавить("simd.simd_make_double8(simd_double4,simd_double4)", "simd_double8", "simd.simd_make_double8 as @Sendable (simd_double4, simd_double4) -> simd_double8", simd.simd_make_double8 as @Sendable (simd_double4, simd_double4) -> simd_double8)
        добавить("simd.simd_make_double8(simd_double8)", "simd_double8", "simd.simd_make_double8 as @Sendable (simd_double8) -> simd_double8", simd.simd_make_double8 as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_make_float16(Float)", "simd_float16", "simd.simd_make_float16 as @Sendable (Float) -> simd_float16", simd.simd_make_float16 as @Sendable (Float) -> simd_float16)
        добавить("simd.simd_make_float16(simd_float16)", "simd_float16", "simd.simd_make_float16 as @Sendable (simd_float16) -> simd_float16", simd.simd_make_float16 as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_make_float16(simd_float2)", "simd_float16", "simd.simd_make_float16 as @Sendable (simd_float2) -> simd_float16", simd.simd_make_float16 as @Sendable (simd_float2) -> simd_float16)
        добавить("simd.simd_make_float16(simd_float3)", "simd_float16", "simd.simd_make_float16 as @Sendable (simd_float3) -> simd_float16", simd.simd_make_float16 as @Sendable (simd_float3) -> simd_float16)
        добавить("simd.simd_make_float16(simd_float4)", "simd_float16", "simd.simd_make_float16 as @Sendable (simd_float4) -> simd_float16", simd.simd_make_float16 as @Sendable (simd_float4) -> simd_float16)
        добавить("simd.simd_make_float16(simd_float8)", "simd_float16", "simd.simd_make_float16 as @Sendable (simd_float8) -> simd_float16", simd.simd_make_float16 as @Sendable (simd_float8) -> simd_float16)
        добавить("simd.simd_make_float16(simd_float8,simd_float8)", "simd_float16", "simd.simd_make_float16 as @Sendable (simd_float8, simd_float8) -> simd_float16", simd.simd_make_float16 as @Sendable (simd_float8, simd_float8) -> simd_float16)
        добавить("simd.simd_make_float2(Float)", "simd_float2", "simd.simd_make_float2 as @Sendable (Float) -> simd_float2", simd.simd_make_float2 as @Sendable (Float) -> simd_float2)
        добавить("simd.simd_make_float2(Float,Float)", "simd_float2", "simd.simd_make_float2 as @Sendable (Float, Float) -> simd_float2", simd.simd_make_float2 as @Sendable (Float, Float) -> simd_float2)
        добавить("simd.simd_make_float2(simd_float16)", "simd_float2", "simd.simd_make_float2 as @Sendable (simd_float16) -> simd_float2", simd.simd_make_float2 as @Sendable (simd_float16) -> simd_float2)
        добавить("simd.simd_make_float2(simd_float2)", "simd_float2", "simd.simd_make_float2 as @Sendable (simd_float2) -> simd_float2", simd.simd_make_float2 as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_make_float2(simd_float3)", "simd_float2", "simd.simd_make_float2 as @Sendable (simd_float3) -> simd_float2", simd.simd_make_float2 as @Sendable (simd_float3) -> simd_float2)
        добавить("simd.simd_make_float2(simd_float4)", "simd_float2", "simd.simd_make_float2 as @Sendable (simd_float4) -> simd_float2", simd.simd_make_float2 as @Sendable (simd_float4) -> simd_float2)
        добавить("simd.simd_make_float2(simd_float8)", "simd_float2", "simd.simd_make_float2 as @Sendable (simd_float8) -> simd_float2", simd.simd_make_float2 as @Sendable (simd_float8) -> simd_float2)
        добавить("simd.simd_make_float3(Float)", "simd_float3", "simd.simd_make_float3 as @Sendable (Float) -> simd_float3", simd.simd_make_float3 as @Sendable (Float) -> simd_float3)
        добавить("simd.simd_make_float3(Float,Float,Float)", "simd_float3", "simd.simd_make_float3 as @Sendable (Float, Float, Float) -> simd_float3", simd.simd_make_float3 as @Sendable (Float, Float, Float) -> simd_float3)
        добавить("simd.simd_make_float3(Float,simd_float2)", "simd_float3", "simd.simd_make_float3 as @Sendable (Float, simd_float2) -> simd_float3", simd.simd_make_float3 as @Sendable (Float, simd_float2) -> simd_float3)
        добавить("simd.simd_make_float3(simd_float16)", "simd_float3", "simd.simd_make_float3 as @Sendable (simd_float16) -> simd_float3", simd.simd_make_float3 as @Sendable (simd_float16) -> simd_float3)
        добавить("simd.simd_make_float3(simd_float2)", "simd_float3", "simd.simd_make_float3 as @Sendable (simd_float2) -> simd_float3", simd.simd_make_float3 as @Sendable (simd_float2) -> simd_float3)
        добавить("simd.simd_make_float3(simd_float2,Float)", "simd_float3", "simd.simd_make_float3 as @Sendable (simd_float2, Float) -> simd_float3", simd.simd_make_float3 as @Sendable (simd_float2, Float) -> simd_float3)
        добавить("simd.simd_make_float3(simd_float3)", "simd_float3", "simd.simd_make_float3 as @Sendable (simd_float3) -> simd_float3", simd.simd_make_float3 as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_make_float3(simd_float4)", "simd_float3", "simd.simd_make_float3 as @Sendable (simd_float4) -> simd_float3", simd.simd_make_float3 as @Sendable (simd_float4) -> simd_float3)
        добавить("simd.simd_make_float3(simd_float8)", "simd_float3", "simd.simd_make_float3 as @Sendable (simd_float8) -> simd_float3", simd.simd_make_float3 as @Sendable (simd_float8) -> simd_float3)
        добавить("simd.simd_make_float4(Float)", "simd_float4", "simd.simd_make_float4 as @Sendable (Float) -> simd_float4", simd.simd_make_float4 as @Sendable (Float) -> simd_float4)
        добавить("simd.simd_make_float4(Float,Float,Float,Float)", "simd_float4", "simd.simd_make_float4 as @Sendable (Float, Float, Float, Float) -> simd_float4", simd.simd_make_float4 as @Sendable (Float, Float, Float, Float) -> simd_float4)
        добавить("simd.simd_make_float4(Float,Float,simd_float2)", "simd_float4", "simd.simd_make_float4 as @Sendable (Float, Float, simd_float2) -> simd_float4", simd.simd_make_float4 as @Sendable (Float, Float, simd_float2) -> simd_float4)
        добавить("simd.simd_make_float4(Float,simd_float2,Float)", "simd_float4", "simd.simd_make_float4 as @Sendable (Float, simd_float2, Float) -> simd_float4", simd.simd_make_float4 as @Sendable (Float, simd_float2, Float) -> simd_float4)
        добавить("simd.simd_make_float4(Float,simd_float3)", "simd_float4", "simd.simd_make_float4 as @Sendable (Float, simd_float3) -> simd_float4", simd.simd_make_float4 as @Sendable (Float, simd_float3) -> simd_float4)
        добавить("simd.simd_make_float4(simd_float16)", "simd_float4", "simd.simd_make_float4 as @Sendable (simd_float16) -> simd_float4", simd.simd_make_float4 as @Sendable (simd_float16) -> simd_float4)
        добавить("simd.simd_make_float4(simd_float2)", "simd_float4", "simd.simd_make_float4 as @Sendable (simd_float2) -> simd_float4", simd.simd_make_float4 as @Sendable (simd_float2) -> simd_float4)
        добавить("simd.simd_make_float4(simd_float2,Float,Float)", "simd_float4", "simd.simd_make_float4 as @Sendable (simd_float2, Float, Float) -> simd_float4", simd.simd_make_float4 as @Sendable (simd_float2, Float, Float) -> simd_float4)
        добавить("simd.simd_make_float4(simd_float2,simd_float2)", "simd_float4", "simd.simd_make_float4 as @Sendable (simd_float2, simd_float2) -> simd_float4", simd.simd_make_float4 as @Sendable (simd_float2, simd_float2) -> simd_float4)
        добавить("simd.simd_make_float4(simd_float3)", "simd_float4", "simd.simd_make_float4 as @Sendable (simd_float3) -> simd_float4", simd.simd_make_float4 as @Sendable (simd_float3) -> simd_float4)
        добавить("simd.simd_make_float4(simd_float3,Float)", "simd_float4", "simd.simd_make_float4 as @Sendable (simd_float3, Float) -> simd_float4", simd.simd_make_float4 as @Sendable (simd_float3, Float) -> simd_float4)
        добавить("simd.simd_make_float4(simd_float4)", "simd_float4", "simd.simd_make_float4 as @Sendable (simd_float4) -> simd_float4", simd.simd_make_float4 as @Sendable (simd_float4) -> simd_float4)
    }

    private mutating func часть2160() {
        добавить("simd.simd_make_float4(simd_float8)", "simd_float4", "simd.simd_make_float4 as @Sendable (simd_float8) -> simd_float4", simd.simd_make_float4 as @Sendable (simd_float8) -> simd_float4)
        добавить("simd.simd_make_float8(Float)", "simd_float8", "simd.simd_make_float8 as @Sendable (Float) -> simd_float8", simd.simd_make_float8 as @Sendable (Float) -> simd_float8)
        добавить("simd.simd_make_float8(simd_float16)", "simd_float8", "simd.simd_make_float8 as @Sendable (simd_float16) -> simd_float8", simd.simd_make_float8 as @Sendable (simd_float16) -> simd_float8)
        добавить("simd.simd_make_float8(simd_float2)", "simd_float8", "simd.simd_make_float8 as @Sendable (simd_float2) -> simd_float8", simd.simd_make_float8 as @Sendable (simd_float2) -> simd_float8)
        добавить("simd.simd_make_float8(simd_float3)", "simd_float8", "simd.simd_make_float8 as @Sendable (simd_float3) -> simd_float8", simd.simd_make_float8 as @Sendable (simd_float3) -> simd_float8)
        добавить("simd.simd_make_float8(simd_float4)", "simd_float8", "simd.simd_make_float8 as @Sendable (simd_float4) -> simd_float8", simd.simd_make_float8 as @Sendable (simd_float4) -> simd_float8)
        добавить("simd.simd_make_float8(simd_float4,simd_float4)", "simd_float8", "simd.simd_make_float8 as @Sendable (simd_float4, simd_float4) -> simd_float8", simd.simd_make_float8 as @Sendable (simd_float4, simd_float4) -> simd_float8)
        добавить("simd.simd_make_float8(simd_float8)", "simd_float8", "simd.simd_make_float8 as @Sendable (simd_float8) -> simd_float8", simd.simd_make_float8 as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_make_half16(Float16)", "simd_half16", "simd.simd_make_half16 as @Sendable (Float16) -> simd_half16", simd.simd_make_half16 as @Sendable (Float16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16(simd_half16)", "simd_half16", "simd.simd_make_half16 as @Sendable (simd_half16) -> simd_half16", simd.simd_make_half16 as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16(simd_half2)", "simd_half16", "simd.simd_make_half16 as @Sendable (simd_half2) -> simd_half16", simd.simd_make_half16 as @Sendable (simd_half2) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16(simd_half3)", "simd_half16", "simd.simd_make_half16 as @Sendable (simd_half3) -> simd_half16", simd.simd_make_half16 as @Sendable (simd_half3) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16(simd_half32)", "simd_half16", "simd.simd_make_half16 as @Sendable (simd_half32) -> simd_half16", simd.simd_make_half16 as @Sendable (simd_half32) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16(simd_half4)", "simd_half16", "simd.simd_make_half16 as @Sendable (simd_half4) -> simd_half16", simd.simd_make_half16 as @Sendable (simd_half4) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16(simd_half8)", "simd_half16", "simd.simd_make_half16 as @Sendable (simd_half8) -> simd_half16", simd.simd_make_half16 as @Sendable (simd_half8) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half16(simd_half8,simd_half8)", "simd_half16", "simd.simd_make_half16 as @Sendable (simd_half8, simd_half8) -> simd_half16", simd.simd_make_half16 as @Sendable (simd_half8, simd_half8) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2(Float16)", "simd_half2", "simd.simd_make_half2 as @Sendable (Float16) -> simd_half2", simd.simd_make_half2 as @Sendable (Float16) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2(Float16,Float16)", "simd_half2", "simd.simd_make_half2 as @Sendable (Float16, Float16) -> simd_half2", simd.simd_make_half2 as @Sendable (Float16, Float16) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2(simd_half16)", "simd_half2", "simd.simd_make_half2 as @Sendable (simd_half16) -> simd_half2", simd.simd_make_half2 as @Sendable (simd_half16) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2(simd_half2)", "simd_half2", "simd.simd_make_half2 as @Sendable (simd_half2) -> simd_half2", simd.simd_make_half2 as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2(simd_half3)", "simd_half2", "simd.simd_make_half2 as @Sendable (simd_half3) -> simd_half2", simd.simd_make_half2 as @Sendable (simd_half3) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2(simd_half32)", "simd_half2", "simd.simd_make_half2 as @Sendable (simd_half32) -> simd_half2", simd.simd_make_half2 as @Sendable (simd_half32) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2(simd_half4)", "simd_half2", "simd.simd_make_half2 as @Sendable (simd_half4) -> simd_half2", simd.simd_make_half2 as @Sendable (simd_half4) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half2(simd_half8)", "simd_half2", "simd.simd_make_half2 as @Sendable (simd_half8) -> simd_half2", simd.simd_make_half2 as @Sendable (simd_half8) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(Float16)", "simd_half3", "simd.simd_make_half3 as @Sendable (Float16) -> simd_half3", simd.simd_make_half3 as @Sendable (Float16) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(Float16,Float16,Float16)", "simd_half3", "simd.simd_make_half3 as @Sendable (Float16, Float16, Float16) -> simd_half3", simd.simd_make_half3 as @Sendable (Float16, Float16, Float16) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(Float16,simd_half2)", "simd_half3", "simd.simd_make_half3 as @Sendable (Float16, simd_half2) -> simd_half3", simd.simd_make_half3 as @Sendable (Float16, simd_half2) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(simd_half16)", "simd_half3", "simd.simd_make_half3 as @Sendable (simd_half16) -> simd_half3", simd.simd_make_half3 as @Sendable (simd_half16) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(simd_half2)", "simd_half3", "simd.simd_make_half3 as @Sendable (simd_half2) -> simd_half3", simd.simd_make_half3 as @Sendable (simd_half2) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(simd_half2,Float16)", "simd_half3", "simd.simd_make_half3 as @Sendable (simd_half2, Float16) -> simd_half3", simd.simd_make_half3 as @Sendable (simd_half2, Float16) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(simd_half3)", "simd_half3", "simd.simd_make_half3 as @Sendable (simd_half3) -> simd_half3", simd.simd_make_half3 as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(simd_half32)", "simd_half3", "simd.simd_make_half3 as @Sendable (simd_half32) -> simd_half3", simd.simd_make_half3 as @Sendable (simd_half32) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(simd_half4)", "simd_half3", "simd.simd_make_half3 as @Sendable (simd_half4) -> simd_half3", simd.simd_make_half3 as @Sendable (simd_half4) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half3(simd_half8)", "simd_half3", "simd.simd_make_half3 as @Sendable (simd_half8) -> simd_half3", simd.simd_make_half3 as @Sendable (simd_half8) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32(Float16)", "simd_half32", "simd.simd_make_half32 as @Sendable (Float16) -> simd_half32", simd.simd_make_half32 as @Sendable (Float16) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32(simd_half16)", "simd_half32", "simd.simd_make_half32 as @Sendable (simd_half16) -> simd_half32", simd.simd_make_half32 as @Sendable (simd_half16) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32(simd_half16,simd_half16)", "simd_half32", "simd.simd_make_half32 as @Sendable (simd_half16, simd_half16) -> simd_half32", simd.simd_make_half32 as @Sendable (simd_half16, simd_half16) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32(simd_half2)", "simd_half32", "simd.simd_make_half32 as @Sendable (simd_half2) -> simd_half32", simd.simd_make_half32 as @Sendable (simd_half2) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32(simd_half3)", "simd_half32", "simd.simd_make_half32 as @Sendable (simd_half3) -> simd_half32", simd.simd_make_half32 as @Sendable (simd_half3) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32(simd_half32)", "simd_half32", "simd.simd_make_half32 as @Sendable (simd_half32) -> simd_half32", simd.simd_make_half32 as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32(simd_half4)", "simd_half32", "simd.simd_make_half32 as @Sendable (simd_half4) -> simd_half32", simd.simd_make_half32 as @Sendable (simd_half4) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half32(simd_half8)", "simd_half32", "simd.simd_make_half32 as @Sendable (simd_half8) -> simd_half32", simd.simd_make_half32 as @Sendable (simd_half8) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(Float16)", "simd_half4", "simd.simd_make_half4 as @Sendable (Float16) -> simd_half4", simd.simd_make_half4 as @Sendable (Float16) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(Float16,Float16,Float16,Float16)", "simd_half4", "simd.simd_make_half4 as @Sendable (Float16, Float16, Float16, Float16) -> simd_half4", simd.simd_make_half4 as @Sendable (Float16, Float16, Float16, Float16) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(Float16,Float16,simd_half2)", "simd_half4", "simd.simd_make_half4 as @Sendable (Float16, Float16, simd_half2) -> simd_half4", simd.simd_make_half4 as @Sendable (Float16, Float16, simd_half2) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(Float16,simd_half2,Float16)", "simd_half4", "simd.simd_make_half4 as @Sendable (Float16, simd_half2, Float16) -> simd_half4", simd.simd_make_half4 as @Sendable (Float16, simd_half2, Float16) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(Float16,simd_half3)", "simd_half4", "simd.simd_make_half4 as @Sendable (Float16, simd_half3) -> simd_half4", simd.simd_make_half4 as @Sendable (Float16, simd_half3) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half16)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half16) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half16) -> simd_half4)
        #endif
    }

    private mutating func часть2208() {
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half2)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half2) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half2) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half2,Float16,Float16)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half2, Float16, Float16) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half2, Float16, Float16) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half2,simd_half2)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half2, simd_half2) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half2, simd_half2) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half3)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half3) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half3) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half3,Float16)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half3, Float16) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half3, Float16) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half32)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half32) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half32) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half4)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half4) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half4(simd_half8)", "simd_half4", "simd.simd_make_half4 as @Sendable (simd_half8) -> simd_half4", simd.simd_make_half4 as @Sendable (simd_half8) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8(Float16)", "simd_half8", "simd.simd_make_half8 as @Sendable (Float16) -> simd_half8", simd.simd_make_half8 as @Sendable (Float16) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8(simd_half16)", "simd_half8", "simd.simd_make_half8 as @Sendable (simd_half16) -> simd_half8", simd.simd_make_half8 as @Sendable (simd_half16) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8(simd_half2)", "simd_half8", "simd.simd_make_half8 as @Sendable (simd_half2) -> simd_half8", simd.simd_make_half8 as @Sendable (simd_half2) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8(simd_half3)", "simd_half8", "simd.simd_make_half8 as @Sendable (simd_half3) -> simd_half8", simd.simd_make_half8 as @Sendable (simd_half3) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8(simd_half32)", "simd_half8", "simd.simd_make_half8 as @Sendable (simd_half32) -> simd_half8", simd.simd_make_half8 as @Sendable (simd_half32) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8(simd_half4)", "simd_half8", "simd.simd_make_half8 as @Sendable (simd_half4) -> simd_half8", simd.simd_make_half8 as @Sendable (simd_half4) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8(simd_half4,simd_half4)", "simd_half8", "simd.simd_make_half8 as @Sendable (simd_half4, simd_half4) -> simd_half8", simd.simd_make_half8 as @Sendable (simd_half4, simd_half4) -> simd_half8)
        #endif
        #if arch(arm64)
        добавить("simd.simd_make_half8(simd_half8)", "simd_half8", "simd.simd_make_half8 as @Sendable (simd_half8) -> simd_half8", simd.simd_make_half8 as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_make_int16(Int32)", "simd_int16", "simd.simd_make_int16 as @Sendable (Int32) -> simd_int16", simd.simd_make_int16 as @Sendable (Int32) -> simd_int16)
        добавить("simd.simd_make_int16(simd_int16)", "simd_int16", "simd.simd_make_int16 as @Sendable (simd_int16) -> simd_int16", simd.simd_make_int16 as @Sendable (simd_int16) -> simd_int16)
        добавить("simd.simd_make_int16(simd_int2)", "simd_int16", "simd.simd_make_int16 as @Sendable (simd_int2) -> simd_int16", simd.simd_make_int16 as @Sendable (simd_int2) -> simd_int16)
        добавить("simd.simd_make_int16(simd_int3)", "simd_int16", "simd.simd_make_int16 as @Sendable (simd_int3) -> simd_int16", simd.simd_make_int16 as @Sendable (simd_int3) -> simd_int16)
        добавить("simd.simd_make_int16(simd_int4)", "simd_int16", "simd.simd_make_int16 as @Sendable (simd_int4) -> simd_int16", simd.simd_make_int16 as @Sendable (simd_int4) -> simd_int16)
        добавить("simd.simd_make_int16(simd_int8)", "simd_int16", "simd.simd_make_int16 as @Sendable (simd_int8) -> simd_int16", simd.simd_make_int16 as @Sendable (simd_int8) -> simd_int16)
        добавить("simd.simd_make_int16(simd_int8,simd_int8)", "simd_int16", "simd.simd_make_int16 as @Sendable (simd_int8, simd_int8) -> simd_int16", simd.simd_make_int16 as @Sendable (simd_int8, simd_int8) -> simd_int16)
        добавить("simd.simd_make_int2(Int32)", "simd_int2", "simd.simd_make_int2 as @Sendable (Int32) -> simd_int2", simd.simd_make_int2 as @Sendable (Int32) -> simd_int2)
        добавить("simd.simd_make_int2(Int32,Int32)", "simd_int2", "simd.simd_make_int2 as @Sendable (Int32, Int32) -> simd_int2", simd.simd_make_int2 as @Sendable (Int32, Int32) -> simd_int2)
        добавить("simd.simd_make_int2(simd_int16)", "simd_int2", "simd.simd_make_int2 as @Sendable (simd_int16) -> simd_int2", simd.simd_make_int2 as @Sendable (simd_int16) -> simd_int2)
        добавить("simd.simd_make_int2(simd_int2)", "simd_int2", "simd.simd_make_int2 as @Sendable (simd_int2) -> simd_int2", simd.simd_make_int2 as @Sendable (simd_int2) -> simd_int2)
        добавить("simd.simd_make_int2(simd_int3)", "simd_int2", "simd.simd_make_int2 as @Sendable (simd_int3) -> simd_int2", simd.simd_make_int2 as @Sendable (simd_int3) -> simd_int2)
        добавить("simd.simd_make_int2(simd_int4)", "simd_int2", "simd.simd_make_int2 as @Sendable (simd_int4) -> simd_int2", simd.simd_make_int2 as @Sendable (simd_int4) -> simd_int2)
        добавить("simd.simd_make_int2(simd_int8)", "simd_int2", "simd.simd_make_int2 as @Sendable (simd_int8) -> simd_int2", simd.simd_make_int2 as @Sendable (simd_int8) -> simd_int2)
        добавить("simd.simd_make_int3(Int32)", "simd_int3", "simd.simd_make_int3 as @Sendable (Int32) -> simd_int3", simd.simd_make_int3 as @Sendable (Int32) -> simd_int3)
        добавить("simd.simd_make_int3(Int32,Int32,Int32)", "simd_int3", "simd.simd_make_int3 as @Sendable (Int32, Int32, Int32) -> simd_int3", simd.simd_make_int3 as @Sendable (Int32, Int32, Int32) -> simd_int3)
        добавить("simd.simd_make_int3(Int32,simd_int2)", "simd_int3", "simd.simd_make_int3 as @Sendable (Int32, simd_int2) -> simd_int3", simd.simd_make_int3 as @Sendable (Int32, simd_int2) -> simd_int3)
        добавить("simd.simd_make_int3(simd_int16)", "simd_int3", "simd.simd_make_int3 as @Sendable (simd_int16) -> simd_int3", simd.simd_make_int3 as @Sendable (simd_int16) -> simd_int3)
        добавить("simd.simd_make_int3(simd_int2)", "simd_int3", "simd.simd_make_int3 as @Sendable (simd_int2) -> simd_int3", simd.simd_make_int3 as @Sendable (simd_int2) -> simd_int3)
        добавить("simd.simd_make_int3(simd_int2,Int32)", "simd_int3", "simd.simd_make_int3 as @Sendable (simd_int2, Int32) -> simd_int3", simd.simd_make_int3 as @Sendable (simd_int2, Int32) -> simd_int3)
        добавить("simd.simd_make_int3(simd_int3)", "simd_int3", "simd.simd_make_int3 as @Sendable (simd_int3) -> simd_int3", simd.simd_make_int3 as @Sendable (simd_int3) -> simd_int3)
        добавить("simd.simd_make_int3(simd_int4)", "simd_int3", "simd.simd_make_int3 as @Sendable (simd_int4) -> simd_int3", simd.simd_make_int3 as @Sendable (simd_int4) -> simd_int3)
        добавить("simd.simd_make_int3(simd_int8)", "simd_int3", "simd.simd_make_int3 as @Sendable (simd_int8) -> simd_int3", simd.simd_make_int3 as @Sendable (simd_int8) -> simd_int3)
        добавить("simd.simd_make_int4(Int32)", "simd_int4", "simd.simd_make_int4 as @Sendable (Int32) -> simd_int4", simd.simd_make_int4 as @Sendable (Int32) -> simd_int4)
        добавить("simd.simd_make_int4(Int32,Int32,Int32,Int32)", "simd_int4", "simd.simd_make_int4 as @Sendable (Int32, Int32, Int32, Int32) -> simd_int4", simd.simd_make_int4 as @Sendable (Int32, Int32, Int32, Int32) -> simd_int4)
        добавить("simd.simd_make_int4(Int32,Int32,simd_int2)", "simd_int4", "simd.simd_make_int4 as @Sendable (Int32, Int32, simd_int2) -> simd_int4", simd.simd_make_int4 as @Sendable (Int32, Int32, simd_int2) -> simd_int4)
        добавить("simd.simd_make_int4(Int32,simd_int2,Int32)", "simd_int4", "simd.simd_make_int4 as @Sendable (Int32, simd_int2, Int32) -> simd_int4", simd.simd_make_int4 as @Sendable (Int32, simd_int2, Int32) -> simd_int4)
        добавить("simd.simd_make_int4(Int32,simd_int3)", "simd_int4", "simd.simd_make_int4 as @Sendable (Int32, simd_int3) -> simd_int4", simd.simd_make_int4 as @Sendable (Int32, simd_int3) -> simd_int4)
        добавить("simd.simd_make_int4(simd_int16)", "simd_int4", "simd.simd_make_int4 as @Sendable (simd_int16) -> simd_int4", simd.simd_make_int4 as @Sendable (simd_int16) -> simd_int4)
        добавить("simd.simd_make_int4(simd_int2)", "simd_int4", "simd.simd_make_int4 as @Sendable (simd_int2) -> simd_int4", simd.simd_make_int4 as @Sendable (simd_int2) -> simd_int4)
        добавить("simd.simd_make_int4(simd_int2,Int32,Int32)", "simd_int4", "simd.simd_make_int4 as @Sendable (simd_int2, Int32, Int32) -> simd_int4", simd.simd_make_int4 as @Sendable (simd_int2, Int32, Int32) -> simd_int4)
        добавить("simd.simd_make_int4(simd_int2,simd_int2)", "simd_int4", "simd.simd_make_int4 as @Sendable (simd_int2, simd_int2) -> simd_int4", simd.simd_make_int4 as @Sendable (simd_int2, simd_int2) -> simd_int4)
    }

    private mutating func часть2256() {
        добавить("simd.simd_make_int4(simd_int3)", "simd_int4", "simd.simd_make_int4 as @Sendable (simd_int3) -> simd_int4", simd.simd_make_int4 as @Sendable (simd_int3) -> simd_int4)
        добавить("simd.simd_make_int4(simd_int3,Int32)", "simd_int4", "simd.simd_make_int4 as @Sendable (simd_int3, Int32) -> simd_int4", simd.simd_make_int4 as @Sendable (simd_int3, Int32) -> simd_int4)
        добавить("simd.simd_make_int4(simd_int4)", "simd_int4", "simd.simd_make_int4 as @Sendable (simd_int4) -> simd_int4", simd.simd_make_int4 as @Sendable (simd_int4) -> simd_int4)
        добавить("simd.simd_make_int4(simd_int8)", "simd_int4", "simd.simd_make_int4 as @Sendable (simd_int8) -> simd_int4", simd.simd_make_int4 as @Sendable (simd_int8) -> simd_int4)
        добавить("simd.simd_make_int8(Int32)", "simd_int8", "simd.simd_make_int8 as @Sendable (Int32) -> simd_int8", simd.simd_make_int8 as @Sendable (Int32) -> simd_int8)
        добавить("simd.simd_make_int8(simd_int16)", "simd_int8", "simd.simd_make_int8 as @Sendable (simd_int16) -> simd_int8", simd.simd_make_int8 as @Sendable (simd_int16) -> simd_int8)
        добавить("simd.simd_make_int8(simd_int2)", "simd_int8", "simd.simd_make_int8 as @Sendable (simd_int2) -> simd_int8", simd.simd_make_int8 as @Sendable (simd_int2) -> simd_int8)
        добавить("simd.simd_make_int8(simd_int3)", "simd_int8", "simd.simd_make_int8 as @Sendable (simd_int3) -> simd_int8", simd.simd_make_int8 as @Sendable (simd_int3) -> simd_int8)
        добавить("simd.simd_make_int8(simd_int4)", "simd_int8", "simd.simd_make_int8 as @Sendable (simd_int4) -> simd_int8", simd.simd_make_int8 as @Sendable (simd_int4) -> simd_int8)
        добавить("simd.simd_make_int8(simd_int4,simd_int4)", "simd_int8", "simd.simd_make_int8 as @Sendable (simd_int4, simd_int4) -> simd_int8", simd.simd_make_int8 as @Sendable (simd_int4, simd_int4) -> simd_int8)
        добавить("simd.simd_make_int8(simd_int8)", "simd_int8", "simd.simd_make_int8 as @Sendable (simd_int8) -> simd_int8", simd.simd_make_int8 as @Sendable (simd_int8) -> simd_int8)
        добавить("simd.simd_make_long2(simd_long1)", "simd_long2", "simd.simd_make_long2 as @Sendable (simd_long1) -> simd_long2", simd.simd_make_long2 as @Sendable (simd_long1) -> simd_long2)
        добавить("simd.simd_make_long2(simd_long1,simd_long1)", "simd_long2", "simd.simd_make_long2 as @Sendable (simd_long1, simd_long1) -> simd_long2", simd.simd_make_long2 as @Sendable (simd_long1, simd_long1) -> simd_long2)
        добавить("simd.simd_make_long2(simd_long2)", "simd_long2", "simd.simd_make_long2 as @Sendable (simd_long2) -> simd_long2", simd.simd_make_long2 as @Sendable (simd_long2) -> simd_long2)
        добавить("simd.simd_make_long2(simd_long3)", "simd_long2", "simd.simd_make_long2 as @Sendable (simd_long3) -> simd_long2", simd.simd_make_long2 as @Sendable (simd_long3) -> simd_long2)
        добавить("simd.simd_make_long2(simd_long4)", "simd_long2", "simd.simd_make_long2 as @Sendable (simd_long4) -> simd_long2", simd.simd_make_long2 as @Sendable (simd_long4) -> simd_long2)
        добавить("simd.simd_make_long2(simd_long8)", "simd_long2", "simd.simd_make_long2 as @Sendable (simd_long8) -> simd_long2", simd.simd_make_long2 as @Sendable (simd_long8) -> simd_long2)
        добавить("simd.simd_make_long3(simd_long1)", "simd_long3", "simd.simd_make_long3 as @Sendable (simd_long1) -> simd_long3", simd.simd_make_long3 as @Sendable (simd_long1) -> simd_long3)
        добавить("simd.simd_make_long3(simd_long1,simd_long1,simd_long1)", "simd_long3", "simd.simd_make_long3 as @Sendable (simd_long1, simd_long1, simd_long1) -> simd_long3", simd.simd_make_long3 as @Sendable (simd_long1, simd_long1, simd_long1) -> simd_long3)
        добавить("simd.simd_make_long3(simd_long1,simd_long2)", "simd_long3", "simd.simd_make_long3 as @Sendable (simd_long1, simd_long2) -> simd_long3", simd.simd_make_long3 as @Sendable (simd_long1, simd_long2) -> simd_long3)
        добавить("simd.simd_make_long3(simd_long2)", "simd_long3", "simd.simd_make_long3 as @Sendable (simd_long2) -> simd_long3", simd.simd_make_long3 as @Sendable (simd_long2) -> simd_long3)
        добавить("simd.simd_make_long3(simd_long2,simd_long1)", "simd_long3", "simd.simd_make_long3 as @Sendable (simd_long2, simd_long1) -> simd_long3", simd.simd_make_long3 as @Sendable (simd_long2, simd_long1) -> simd_long3)
        добавить("simd.simd_make_long3(simd_long3)", "simd_long3", "simd.simd_make_long3 as @Sendable (simd_long3) -> simd_long3", simd.simd_make_long3 as @Sendable (simd_long3) -> simd_long3)
        добавить("simd.simd_make_long3(simd_long4)", "simd_long3", "simd.simd_make_long3 as @Sendable (simd_long4) -> simd_long3", simd.simd_make_long3 as @Sendable (simd_long4) -> simd_long3)
        добавить("simd.simd_make_long3(simd_long8)", "simd_long3", "simd.simd_make_long3 as @Sendable (simd_long8) -> simd_long3", simd.simd_make_long3 as @Sendable (simd_long8) -> simd_long3)
        добавить("simd.simd_make_long4(simd_long1)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long1) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long1) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long1,simd_long1,simd_long1,simd_long1)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long1, simd_long1, simd_long1, simd_long1) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long1, simd_long1, simd_long1, simd_long1) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long1,simd_long1,simd_long2)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long1, simd_long1, simd_long2) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long1, simd_long1, simd_long2) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long1,simd_long2,simd_long1)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long1, simd_long2, simd_long1) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long1, simd_long2, simd_long1) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long1,simd_long3)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long1, simd_long3) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long1, simd_long3) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long2)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long2) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long2) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long2,simd_long1,simd_long1)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long2, simd_long1, simd_long1) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long2, simd_long1, simd_long1) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long2,simd_long2)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long2, simd_long2) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long2, simd_long2) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long3)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long3) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long3) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long3,simd_long1)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long3, simd_long1) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long3, simd_long1) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long4)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long4) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long4) -> simd_long4)
        добавить("simd.simd_make_long4(simd_long8)", "simd_long4", "simd.simd_make_long4 as @Sendable (simd_long8) -> simd_long4", simd.simd_make_long4 as @Sendable (simd_long8) -> simd_long4)
        добавить("simd.simd_make_long8(simd_long1)", "simd_long8", "simd.simd_make_long8 as @Sendable (simd_long1) -> simd_long8", simd.simd_make_long8 as @Sendable (simd_long1) -> simd_long8)
        добавить("simd.simd_make_long8(simd_long2)", "simd_long8", "simd.simd_make_long8 as @Sendable (simd_long2) -> simd_long8", simd.simd_make_long8 as @Sendable (simd_long2) -> simd_long8)
        добавить("simd.simd_make_long8(simd_long3)", "simd_long8", "simd.simd_make_long8 as @Sendable (simd_long3) -> simd_long8", simd.simd_make_long8 as @Sendable (simd_long3) -> simd_long8)
        добавить("simd.simd_make_long8(simd_long4)", "simd_long8", "simd.simd_make_long8 as @Sendable (simd_long4) -> simd_long8", simd.simd_make_long8 as @Sendable (simd_long4) -> simd_long8)
        добавить("simd.simd_make_long8(simd_long4,simd_long4)", "simd_long8", "simd.simd_make_long8 as @Sendable (simd_long4, simd_long4) -> simd_long8", simd.simd_make_long8 as @Sendable (simd_long4, simd_long4) -> simd_long8)
        добавить("simd.simd_make_long8(simd_long8)", "simd_long8", "simd.simd_make_long8 as @Sendable (simd_long8) -> simd_long8", simd.simd_make_long8 as @Sendable (simd_long8) -> simd_long8)
        добавить("simd.simd_make_short16(Int16)", "simd_short16", "simd.simd_make_short16 as @Sendable (Int16) -> simd_short16", simd.simd_make_short16 as @Sendable (Int16) -> simd_short16)
        добавить("simd.simd_make_short16(simd_short16)", "simd_short16", "simd.simd_make_short16 as @Sendable (simd_short16) -> simd_short16", simd.simd_make_short16 as @Sendable (simd_short16) -> simd_short16)
        добавить("simd.simd_make_short16(simd_short2)", "simd_short16", "simd.simd_make_short16 as @Sendable (simd_short2) -> simd_short16", simd.simd_make_short16 as @Sendable (simd_short2) -> simd_short16)
        добавить("simd.simd_make_short16(simd_short3)", "simd_short16", "simd.simd_make_short16 as @Sendable (simd_short3) -> simd_short16", simd.simd_make_short16 as @Sendable (simd_short3) -> simd_short16)
        добавить("simd.simd_make_short16(simd_short32)", "simd_short16", "simd.simd_make_short16 as @Sendable (simd_short32) -> simd_short16", simd.simd_make_short16 as @Sendable (simd_short32) -> simd_short16)
    }

    private mutating func часть2304() {
        добавить("simd.simd_make_short16(simd_short4)", "simd_short16", "simd.simd_make_short16 as @Sendable (simd_short4) -> simd_short16", simd.simd_make_short16 as @Sendable (simd_short4) -> simd_short16)
        добавить("simd.simd_make_short16(simd_short8)", "simd_short16", "simd.simd_make_short16 as @Sendable (simd_short8) -> simd_short16", simd.simd_make_short16 as @Sendable (simd_short8) -> simd_short16)
        добавить("simd.simd_make_short16(simd_short8,simd_short8)", "simd_short16", "simd.simd_make_short16 as @Sendable (simd_short8, simd_short8) -> simd_short16", simd.simd_make_short16 as @Sendable (simd_short8, simd_short8) -> simd_short16)
        добавить("simd.simd_make_short2(Int16)", "simd_short2", "simd.simd_make_short2 as @Sendable (Int16) -> simd_short2", simd.simd_make_short2 as @Sendable (Int16) -> simd_short2)
        добавить("simd.simd_make_short2(Int16,Int16)", "simd_short2", "simd.simd_make_short2 as @Sendable (Int16, Int16) -> simd_short2", simd.simd_make_short2 as @Sendable (Int16, Int16) -> simd_short2)
        добавить("simd.simd_make_short2(simd_short16)", "simd_short2", "simd.simd_make_short2 as @Sendable (simd_short16) -> simd_short2", simd.simd_make_short2 as @Sendable (simd_short16) -> simd_short2)
        добавить("simd.simd_make_short2(simd_short2)", "simd_short2", "simd.simd_make_short2 as @Sendable (simd_short2) -> simd_short2", simd.simd_make_short2 as @Sendable (simd_short2) -> simd_short2)
        добавить("simd.simd_make_short2(simd_short3)", "simd_short2", "simd.simd_make_short2 as @Sendable (simd_short3) -> simd_short2", simd.simd_make_short2 as @Sendable (simd_short3) -> simd_short2)
        добавить("simd.simd_make_short2(simd_short32)", "simd_short2", "simd.simd_make_short2 as @Sendable (simd_short32) -> simd_short2", simd.simd_make_short2 as @Sendable (simd_short32) -> simd_short2)
        добавить("simd.simd_make_short2(simd_short4)", "simd_short2", "simd.simd_make_short2 as @Sendable (simd_short4) -> simd_short2", simd.simd_make_short2 as @Sendable (simd_short4) -> simd_short2)
        добавить("simd.simd_make_short2(simd_short8)", "simd_short2", "simd.simd_make_short2 as @Sendable (simd_short8) -> simd_short2", simd.simd_make_short2 as @Sendable (simd_short8) -> simd_short2)
        добавить("simd.simd_make_short3(Int16)", "simd_short3", "simd.simd_make_short3 as @Sendable (Int16) -> simd_short3", simd.simd_make_short3 as @Sendable (Int16) -> simd_short3)
        добавить("simd.simd_make_short3(Int16,Int16,Int16)", "simd_short3", "simd.simd_make_short3 as @Sendable (Int16, Int16, Int16) -> simd_short3", simd.simd_make_short3 as @Sendable (Int16, Int16, Int16) -> simd_short3)
        добавить("simd.simd_make_short3(Int16,simd_short2)", "simd_short3", "simd.simd_make_short3 as @Sendable (Int16, simd_short2) -> simd_short3", simd.simd_make_short3 as @Sendable (Int16, simd_short2) -> simd_short3)
        добавить("simd.simd_make_short3(simd_short16)", "simd_short3", "simd.simd_make_short3 as @Sendable (simd_short16) -> simd_short3", simd.simd_make_short3 as @Sendable (simd_short16) -> simd_short3)
        добавить("simd.simd_make_short3(simd_short2)", "simd_short3", "simd.simd_make_short3 as @Sendable (simd_short2) -> simd_short3", simd.simd_make_short3 as @Sendable (simd_short2) -> simd_short3)
        добавить("simd.simd_make_short3(simd_short2,Int16)", "simd_short3", "simd.simd_make_short3 as @Sendable (simd_short2, Int16) -> simd_short3", simd.simd_make_short3 as @Sendable (simd_short2, Int16) -> simd_short3)
        добавить("simd.simd_make_short3(simd_short3)", "simd_short3", "simd.simd_make_short3 as @Sendable (simd_short3) -> simd_short3", simd.simd_make_short3 as @Sendable (simd_short3) -> simd_short3)
        добавить("simd.simd_make_short3(simd_short32)", "simd_short3", "simd.simd_make_short3 as @Sendable (simd_short32) -> simd_short3", simd.simd_make_short3 as @Sendable (simd_short32) -> simd_short3)
        добавить("simd.simd_make_short3(simd_short4)", "simd_short3", "simd.simd_make_short3 as @Sendable (simd_short4) -> simd_short3", simd.simd_make_short3 as @Sendable (simd_short4) -> simd_short3)
        добавить("simd.simd_make_short3(simd_short8)", "simd_short3", "simd.simd_make_short3 as @Sendable (simd_short8) -> simd_short3", simd.simd_make_short3 as @Sendable (simd_short8) -> simd_short3)
        добавить("simd.simd_make_short32(Int16)", "simd_short32", "simd.simd_make_short32 as @Sendable (Int16) -> simd_short32", simd.simd_make_short32 as @Sendable (Int16) -> simd_short32)
        добавить("simd.simd_make_short32(simd_short16)", "simd_short32", "simd.simd_make_short32 as @Sendable (simd_short16) -> simd_short32", simd.simd_make_short32 as @Sendable (simd_short16) -> simd_short32)
        добавить("simd.simd_make_short32(simd_short16,simd_short16)", "simd_short32", "simd.simd_make_short32 as @Sendable (simd_short16, simd_short16) -> simd_short32", simd.simd_make_short32 as @Sendable (simd_short16, simd_short16) -> simd_short32)
        добавить("simd.simd_make_short32(simd_short2)", "simd_short32", "simd.simd_make_short32 as @Sendable (simd_short2) -> simd_short32", simd.simd_make_short32 as @Sendable (simd_short2) -> simd_short32)
        добавить("simd.simd_make_short32(simd_short3)", "simd_short32", "simd.simd_make_short32 as @Sendable (simd_short3) -> simd_short32", simd.simd_make_short32 as @Sendable (simd_short3) -> simd_short32)
        добавить("simd.simd_make_short32(simd_short32)", "simd_short32", "simd.simd_make_short32 as @Sendable (simd_short32) -> simd_short32", simd.simd_make_short32 as @Sendable (simd_short32) -> simd_short32)
        добавить("simd.simd_make_short32(simd_short4)", "simd_short32", "simd.simd_make_short32 as @Sendable (simd_short4) -> simd_short32", simd.simd_make_short32 as @Sendable (simd_short4) -> simd_short32)
        добавить("simd.simd_make_short32(simd_short8)", "simd_short32", "simd.simd_make_short32 as @Sendable (simd_short8) -> simd_short32", simd.simd_make_short32 as @Sendable (simd_short8) -> simd_short32)
        добавить("simd.simd_make_short4(Int16)", "simd_short4", "simd.simd_make_short4 as @Sendable (Int16) -> simd_short4", simd.simd_make_short4 as @Sendable (Int16) -> simd_short4)
        добавить("simd.simd_make_short4(Int16,Int16,Int16,Int16)", "simd_short4", "simd.simd_make_short4 as @Sendable (Int16, Int16, Int16, Int16) -> simd_short4", simd.simd_make_short4 as @Sendable (Int16, Int16, Int16, Int16) -> simd_short4)
        добавить("simd.simd_make_short4(Int16,Int16,simd_short2)", "simd_short4", "simd.simd_make_short4 as @Sendable (Int16, Int16, simd_short2) -> simd_short4", simd.simd_make_short4 as @Sendable (Int16, Int16, simd_short2) -> simd_short4)
        добавить("simd.simd_make_short4(Int16,simd_short2,Int16)", "simd_short4", "simd.simd_make_short4 as @Sendable (Int16, simd_short2, Int16) -> simd_short4", simd.simd_make_short4 as @Sendable (Int16, simd_short2, Int16) -> simd_short4)
        добавить("simd.simd_make_short4(Int16,simd_short3)", "simd_short4", "simd.simd_make_short4 as @Sendable (Int16, simd_short3) -> simd_short4", simd.simd_make_short4 as @Sendable (Int16, simd_short3) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short16)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short16) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short16) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short2)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short2) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short2) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short2,Int16,Int16)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short2, Int16, Int16) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short2, Int16, Int16) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short2,simd_short2)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short2, simd_short2) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short2, simd_short2) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short3)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short3) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short3) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short3,Int16)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short3, Int16) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short3, Int16) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short32)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short32) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short32) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short4)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short4) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short4) -> simd_short4)
        добавить("simd.simd_make_short4(simd_short8)", "simd_short4", "simd.simd_make_short4 as @Sendable (simd_short8) -> simd_short4", simd.simd_make_short4 as @Sendable (simd_short8) -> simd_short4)
        добавить("simd.simd_make_short8(Int16)", "simd_short8", "simd.simd_make_short8 as @Sendable (Int16) -> simd_short8", simd.simd_make_short8 as @Sendable (Int16) -> simd_short8)
        добавить("simd.simd_make_short8(simd_short16)", "simd_short8", "simd.simd_make_short8 as @Sendable (simd_short16) -> simd_short8", simd.simd_make_short8 as @Sendable (simd_short16) -> simd_short8)
        добавить("simd.simd_make_short8(simd_short2)", "simd_short8", "simd.simd_make_short8 as @Sendable (simd_short2) -> simd_short8", simd.simd_make_short8 as @Sendable (simd_short2) -> simd_short8)
        добавить("simd.simd_make_short8(simd_short3)", "simd_short8", "simd.simd_make_short8 as @Sendable (simd_short3) -> simd_short8", simd.simd_make_short8 as @Sendable (simd_short3) -> simd_short8)
        добавить("simd.simd_make_short8(simd_short32)", "simd_short8", "simd.simd_make_short8 as @Sendable (simd_short32) -> simd_short8", simd.simd_make_short8 as @Sendable (simd_short32) -> simd_short8)
    }

    private mutating func часть2352() {
        добавить("simd.simd_make_short8(simd_short4)", "simd_short8", "simd.simd_make_short8 as @Sendable (simd_short4) -> simd_short8", simd.simd_make_short8 as @Sendable (simd_short4) -> simd_short8)
        добавить("simd.simd_make_short8(simd_short4,simd_short4)", "simd_short8", "simd.simd_make_short8 as @Sendable (simd_short4, simd_short4) -> simd_short8", simd.simd_make_short8 as @Sendable (simd_short4, simd_short4) -> simd_short8)
        добавить("simd.simd_make_short8(simd_short8)", "simd_short8", "simd.simd_make_short8 as @Sendable (simd_short8) -> simd_short8", simd.simd_make_short8 as @Sendable (simd_short8) -> simd_short8)
        добавить("simd.simd_make_uchar16(UInt8)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (UInt8) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (UInt8) -> simd_uchar16)
        добавить("simd.simd_make_uchar16(simd_uchar16)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (simd_uchar16) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (simd_uchar16) -> simd_uchar16)
        добавить("simd.simd_make_uchar16(simd_uchar2)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (simd_uchar2) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (simd_uchar2) -> simd_uchar16)
        добавить("simd.simd_make_uchar16(simd_uchar3)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (simd_uchar3) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (simd_uchar3) -> simd_uchar16)
        добавить("simd.simd_make_uchar16(simd_uchar32)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (simd_uchar32) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (simd_uchar32) -> simd_uchar16)
        добавить("simd.simd_make_uchar16(simd_uchar4)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (simd_uchar4) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (simd_uchar4) -> simd_uchar16)
        добавить("simd.simd_make_uchar16(simd_uchar64)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (simd_uchar64) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (simd_uchar64) -> simd_uchar16)
        добавить("simd.simd_make_uchar16(simd_uchar8)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (simd_uchar8) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (simd_uchar8) -> simd_uchar16)
        добавить("simd.simd_make_uchar16(simd_uchar8,simd_uchar8)", "simd_uchar16", "simd.simd_make_uchar16 as @Sendable (simd_uchar8, simd_uchar8) -> simd_uchar16", simd.simd_make_uchar16 as @Sendable (simd_uchar8, simd_uchar8) -> simd_uchar16)
        добавить("simd.simd_make_uchar2(UInt8)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (UInt8) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (UInt8) -> simd_uchar2)
        добавить("simd.simd_make_uchar2(UInt8,UInt8)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (UInt8, UInt8) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (UInt8, UInt8) -> simd_uchar2)
        добавить("simd.simd_make_uchar2(simd_uchar16)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (simd_uchar16) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (simd_uchar16) -> simd_uchar2)
        добавить("simd.simd_make_uchar2(simd_uchar2)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (simd_uchar2) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (simd_uchar2) -> simd_uchar2)
        добавить("simd.simd_make_uchar2(simd_uchar3)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (simd_uchar3) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (simd_uchar3) -> simd_uchar2)
        добавить("simd.simd_make_uchar2(simd_uchar32)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (simd_uchar32) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (simd_uchar32) -> simd_uchar2)
        добавить("simd.simd_make_uchar2(simd_uchar4)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (simd_uchar4) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (simd_uchar4) -> simd_uchar2)
        добавить("simd.simd_make_uchar2(simd_uchar64)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (simd_uchar64) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (simd_uchar64) -> simd_uchar2)
        добавить("simd.simd_make_uchar2(simd_uchar8)", "simd_uchar2", "simd.simd_make_uchar2 as @Sendable (simd_uchar8) -> simd_uchar2", simd.simd_make_uchar2 as @Sendable (simd_uchar8) -> simd_uchar2)
        добавить("simd.simd_make_uchar3(UInt8)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (UInt8) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (UInt8) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(UInt8,UInt8,UInt8)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (UInt8, UInt8, UInt8) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (UInt8, UInt8, UInt8) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(UInt8,simd_uchar2)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (UInt8, simd_uchar2) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (UInt8, simd_uchar2) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(simd_uchar16)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (simd_uchar16) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (simd_uchar16) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(simd_uchar2)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (simd_uchar2) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (simd_uchar2) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(simd_uchar2,UInt8)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (simd_uchar2, UInt8) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (simd_uchar2, UInt8) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(simd_uchar3)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (simd_uchar3) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (simd_uchar3) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(simd_uchar32)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (simd_uchar32) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (simd_uchar32) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(simd_uchar4)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (simd_uchar4) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (simd_uchar4) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(simd_uchar64)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (simd_uchar64) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (simd_uchar64) -> simd_uchar3)
        добавить("simd.simd_make_uchar3(simd_uchar8)", "simd_uchar3", "simd.simd_make_uchar3 as @Sendable (simd_uchar8) -> simd_uchar3", simd.simd_make_uchar3 as @Sendable (simd_uchar8) -> simd_uchar3)
        добавить("simd.simd_make_uchar32(UInt8)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (UInt8) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (UInt8) -> simd_uchar32)
        добавить("simd.simd_make_uchar32(simd_uchar16)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (simd_uchar16) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (simd_uchar16) -> simd_uchar32)
        добавить("simd.simd_make_uchar32(simd_uchar16,simd_uchar16)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (simd_uchar16, simd_uchar16) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (simd_uchar16, simd_uchar16) -> simd_uchar32)
        добавить("simd.simd_make_uchar32(simd_uchar2)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (simd_uchar2) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (simd_uchar2) -> simd_uchar32)
        добавить("simd.simd_make_uchar32(simd_uchar3)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (simd_uchar3) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (simd_uchar3) -> simd_uchar32)
        добавить("simd.simd_make_uchar32(simd_uchar32)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (simd_uchar32) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (simd_uchar32) -> simd_uchar32)
        добавить("simd.simd_make_uchar32(simd_uchar4)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (simd_uchar4) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (simd_uchar4) -> simd_uchar32)
        добавить("simd.simd_make_uchar32(simd_uchar64)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (simd_uchar64) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (simd_uchar64) -> simd_uchar32)
        добавить("simd.simd_make_uchar32(simd_uchar8)", "simd_uchar32", "simd.simd_make_uchar32 as @Sendable (simd_uchar8) -> simd_uchar32", simd.simd_make_uchar32 as @Sendable (simd_uchar8) -> simd_uchar32)
        добавить("simd.simd_make_uchar4(UInt8)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (UInt8) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (UInt8) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(UInt8,UInt8,UInt8,UInt8)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (UInt8, UInt8, UInt8, UInt8) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (UInt8, UInt8, UInt8, UInt8) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(UInt8,UInt8,simd_uchar2)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (UInt8, UInt8, simd_uchar2) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (UInt8, UInt8, simd_uchar2) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(UInt8,simd_uchar2,UInt8)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (UInt8, simd_uchar2, UInt8) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (UInt8, simd_uchar2, UInt8) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(UInt8,simd_uchar3)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (UInt8, simd_uchar3) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (UInt8, simd_uchar3) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar16)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar16) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar16) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar2)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar2) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar2) -> simd_uchar4)
    }

    private mutating func часть2400() {
        добавить("simd.simd_make_uchar4(simd_uchar2,UInt8,UInt8)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar2, UInt8, UInt8) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar2, UInt8, UInt8) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar2,simd_uchar2)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar2, simd_uchar2) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar2, simd_uchar2) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar3)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar3) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar3) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar3,UInt8)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar3, UInt8) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar3, UInt8) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar32)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar32) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar32) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar4)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar4) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar4) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar64)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar64) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar64) -> simd_uchar4)
        добавить("simd.simd_make_uchar4(simd_uchar8)", "simd_uchar4", "simd.simd_make_uchar4 as @Sendable (simd_uchar8) -> simd_uchar4", simd.simd_make_uchar4 as @Sendable (simd_uchar8) -> simd_uchar4)
        добавить("simd.simd_make_uchar64(UInt8)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (UInt8) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (UInt8) -> simd_uchar64)
        добавить("simd.simd_make_uchar64(simd_uchar16)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (simd_uchar16) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (simd_uchar16) -> simd_uchar64)
        добавить("simd.simd_make_uchar64(simd_uchar2)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (simd_uchar2) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (simd_uchar2) -> simd_uchar64)
        добавить("simd.simd_make_uchar64(simd_uchar3)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (simd_uchar3) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (simd_uchar3) -> simd_uchar64)
        добавить("simd.simd_make_uchar64(simd_uchar32)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (simd_uchar32) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (simd_uchar32) -> simd_uchar64)
        добавить("simd.simd_make_uchar64(simd_uchar32,simd_uchar32)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (simd_uchar32, simd_uchar32) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (simd_uchar32, simd_uchar32) -> simd_uchar64)
        добавить("simd.simd_make_uchar64(simd_uchar4)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (simd_uchar4) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (simd_uchar4) -> simd_uchar64)
        добавить("simd.simd_make_uchar64(simd_uchar64)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (simd_uchar64) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (simd_uchar64) -> simd_uchar64)
        добавить("simd.simd_make_uchar64(simd_uchar8)", "simd_uchar64", "simd.simd_make_uchar64 as @Sendable (simd_uchar8) -> simd_uchar64", simd.simd_make_uchar64 as @Sendable (simd_uchar8) -> simd_uchar64)
        добавить("simd.simd_make_uchar8(UInt8)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (UInt8) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (UInt8) -> simd_uchar8)
        добавить("simd.simd_make_uchar8(simd_uchar16)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (simd_uchar16) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (simd_uchar16) -> simd_uchar8)
        добавить("simd.simd_make_uchar8(simd_uchar2)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (simd_uchar2) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (simd_uchar2) -> simd_uchar8)
        добавить("simd.simd_make_uchar8(simd_uchar3)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (simd_uchar3) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (simd_uchar3) -> simd_uchar8)
        добавить("simd.simd_make_uchar8(simd_uchar32)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (simd_uchar32) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (simd_uchar32) -> simd_uchar8)
        добавить("simd.simd_make_uchar8(simd_uchar4)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (simd_uchar4) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (simd_uchar4) -> simd_uchar8)
        добавить("simd.simd_make_uchar8(simd_uchar4,simd_uchar4)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (simd_uchar4, simd_uchar4) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (simd_uchar4, simd_uchar4) -> simd_uchar8)
        добавить("simd.simd_make_uchar8(simd_uchar64)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (simd_uchar64) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (simd_uchar64) -> simd_uchar8)
        добавить("simd.simd_make_uchar8(simd_uchar8)", "simd_uchar8", "simd.simd_make_uchar8 as @Sendable (simd_uchar8) -> simd_uchar8", simd.simd_make_uchar8 as @Sendable (simd_uchar8) -> simd_uchar8)
        добавить("simd.simd_make_uint16(UInt32)", "simd_uint16", "simd.simd_make_uint16 as @Sendable (UInt32) -> simd_uint16", simd.simd_make_uint16 as @Sendable (UInt32) -> simd_uint16)
        добавить("simd.simd_make_uint16(simd_uint16)", "simd_uint16", "simd.simd_make_uint16 as @Sendable (simd_uint16) -> simd_uint16", simd.simd_make_uint16 as @Sendable (simd_uint16) -> simd_uint16)
        добавить("simd.simd_make_uint16(simd_uint2)", "simd_uint16", "simd.simd_make_uint16 as @Sendable (simd_uint2) -> simd_uint16", simd.simd_make_uint16 as @Sendable (simd_uint2) -> simd_uint16)
        добавить("simd.simd_make_uint16(simd_uint3)", "simd_uint16", "simd.simd_make_uint16 as @Sendable (simd_uint3) -> simd_uint16", simd.simd_make_uint16 as @Sendable (simd_uint3) -> simd_uint16)
        добавить("simd.simd_make_uint16(simd_uint4)", "simd_uint16", "simd.simd_make_uint16 as @Sendable (simd_uint4) -> simd_uint16", simd.simd_make_uint16 as @Sendable (simd_uint4) -> simd_uint16)
        добавить("simd.simd_make_uint16(simd_uint8)", "simd_uint16", "simd.simd_make_uint16 as @Sendable (simd_uint8) -> simd_uint16", simd.simd_make_uint16 as @Sendable (simd_uint8) -> simd_uint16)
        добавить("simd.simd_make_uint16(simd_uint8,simd_uint8)", "simd_uint16", "simd.simd_make_uint16 as @Sendable (simd_uint8, simd_uint8) -> simd_uint16", simd.simd_make_uint16 as @Sendable (simd_uint8, simd_uint8) -> simd_uint16)
        добавить("simd.simd_make_uint2(UInt32)", "simd_uint2", "simd.simd_make_uint2 as @Sendable (UInt32) -> simd_uint2", simd.simd_make_uint2 as @Sendable (UInt32) -> simd_uint2)
        добавить("simd.simd_make_uint2(UInt32,UInt32)", "simd_uint2", "simd.simd_make_uint2 as @Sendable (UInt32, UInt32) -> simd_uint2", simd.simd_make_uint2 as @Sendable (UInt32, UInt32) -> simd_uint2)
        добавить("simd.simd_make_uint2(simd_uint16)", "simd_uint2", "simd.simd_make_uint2 as @Sendable (simd_uint16) -> simd_uint2", simd.simd_make_uint2 as @Sendable (simd_uint16) -> simd_uint2)
        добавить("simd.simd_make_uint2(simd_uint2)", "simd_uint2", "simd.simd_make_uint2 as @Sendable (simd_uint2) -> simd_uint2", simd.simd_make_uint2 as @Sendable (simd_uint2) -> simd_uint2)
        добавить("simd.simd_make_uint2(simd_uint3)", "simd_uint2", "simd.simd_make_uint2 as @Sendable (simd_uint3) -> simd_uint2", simd.simd_make_uint2 as @Sendable (simd_uint3) -> simd_uint2)
        добавить("simd.simd_make_uint2(simd_uint4)", "simd_uint2", "simd.simd_make_uint2 as @Sendable (simd_uint4) -> simd_uint2", simd.simd_make_uint2 as @Sendable (simd_uint4) -> simd_uint2)
        добавить("simd.simd_make_uint2(simd_uint8)", "simd_uint2", "simd.simd_make_uint2 as @Sendable (simd_uint8) -> simd_uint2", simd.simd_make_uint2 as @Sendable (simd_uint8) -> simd_uint2)
        добавить("simd.simd_make_uint3(UInt32)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (UInt32) -> simd_uint3", simd.simd_make_uint3 as @Sendable (UInt32) -> simd_uint3)
        добавить("simd.simd_make_uint3(UInt32,UInt32,UInt32)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (UInt32, UInt32, UInt32) -> simd_uint3", simd.simd_make_uint3 as @Sendable (UInt32, UInt32, UInt32) -> simd_uint3)
        добавить("simd.simd_make_uint3(UInt32,simd_uint2)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (UInt32, simd_uint2) -> simd_uint3", simd.simd_make_uint3 as @Sendable (UInt32, simd_uint2) -> simd_uint3)
        добавить("simd.simd_make_uint3(simd_uint16)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (simd_uint16) -> simd_uint3", simd.simd_make_uint3 as @Sendable (simd_uint16) -> simd_uint3)
        добавить("simd.simd_make_uint3(simd_uint2)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (simd_uint2) -> simd_uint3", simd.simd_make_uint3 as @Sendable (simd_uint2) -> simd_uint3)
        добавить("simd.simd_make_uint3(simd_uint2,UInt32)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (simd_uint2, UInt32) -> simd_uint3", simd.simd_make_uint3 as @Sendable (simd_uint2, UInt32) -> simd_uint3)
        добавить("simd.simd_make_uint3(simd_uint3)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (simd_uint3) -> simd_uint3", simd.simd_make_uint3 as @Sendable (simd_uint3) -> simd_uint3)
        добавить("simd.simd_make_uint3(simd_uint4)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (simd_uint4) -> simd_uint3", simd.simd_make_uint3 as @Sendable (simd_uint4) -> simd_uint3)
    }

    private mutating func часть2448() {
        добавить("simd.simd_make_uint3(simd_uint8)", "simd_uint3", "simd.simd_make_uint3 as @Sendable (simd_uint8) -> simd_uint3", simd.simd_make_uint3 as @Sendable (simd_uint8) -> simd_uint3)
        добавить("simd.simd_make_uint4(UInt32)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (UInt32) -> simd_uint4", simd.simd_make_uint4 as @Sendable (UInt32) -> simd_uint4)
        добавить("simd.simd_make_uint4(UInt32,UInt32,UInt32,UInt32)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (UInt32, UInt32, UInt32, UInt32) -> simd_uint4", simd.simd_make_uint4 as @Sendable (UInt32, UInt32, UInt32, UInt32) -> simd_uint4)
        добавить("simd.simd_make_uint4(UInt32,UInt32,simd_uint2)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (UInt32, UInt32, simd_uint2) -> simd_uint4", simd.simd_make_uint4 as @Sendable (UInt32, UInt32, simd_uint2) -> simd_uint4)
        добавить("simd.simd_make_uint4(UInt32,simd_uint2,UInt32)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (UInt32, simd_uint2, UInt32) -> simd_uint4", simd.simd_make_uint4 as @Sendable (UInt32, simd_uint2, UInt32) -> simd_uint4)
        добавить("simd.simd_make_uint4(UInt32,simd_uint3)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (UInt32, simd_uint3) -> simd_uint4", simd.simd_make_uint4 as @Sendable (UInt32, simd_uint3) -> simd_uint4)
        добавить("simd.simd_make_uint4(simd_uint16)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (simd_uint16) -> simd_uint4", simd.simd_make_uint4 as @Sendable (simd_uint16) -> simd_uint4)
        добавить("simd.simd_make_uint4(simd_uint2)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (simd_uint2) -> simd_uint4", simd.simd_make_uint4 as @Sendable (simd_uint2) -> simd_uint4)
        добавить("simd.simd_make_uint4(simd_uint2,UInt32,UInt32)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (simd_uint2, UInt32, UInt32) -> simd_uint4", simd.simd_make_uint4 as @Sendable (simd_uint2, UInt32, UInt32) -> simd_uint4)
        добавить("simd.simd_make_uint4(simd_uint2,simd_uint2)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (simd_uint2, simd_uint2) -> simd_uint4", simd.simd_make_uint4 as @Sendable (simd_uint2, simd_uint2) -> simd_uint4)
        добавить("simd.simd_make_uint4(simd_uint3)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (simd_uint3) -> simd_uint4", simd.simd_make_uint4 as @Sendable (simd_uint3) -> simd_uint4)
        добавить("simd.simd_make_uint4(simd_uint3,UInt32)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (simd_uint3, UInt32) -> simd_uint4", simd.simd_make_uint4 as @Sendable (simd_uint3, UInt32) -> simd_uint4)
        добавить("simd.simd_make_uint4(simd_uint4)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (simd_uint4) -> simd_uint4", simd.simd_make_uint4 as @Sendable (simd_uint4) -> simd_uint4)
        добавить("simd.simd_make_uint4(simd_uint8)", "simd_uint4", "simd.simd_make_uint4 as @Sendable (simd_uint8) -> simd_uint4", simd.simd_make_uint4 as @Sendable (simd_uint8) -> simd_uint4)
        добавить("simd.simd_make_uint8(UInt32)", "simd_uint8", "simd.simd_make_uint8 as @Sendable (UInt32) -> simd_uint8", simd.simd_make_uint8 as @Sendable (UInt32) -> simd_uint8)
        добавить("simd.simd_make_uint8(simd_uint16)", "simd_uint8", "simd.simd_make_uint8 as @Sendable (simd_uint16) -> simd_uint8", simd.simd_make_uint8 as @Sendable (simd_uint16) -> simd_uint8)
        добавить("simd.simd_make_uint8(simd_uint2)", "simd_uint8", "simd.simd_make_uint8 as @Sendable (simd_uint2) -> simd_uint8", simd.simd_make_uint8 as @Sendable (simd_uint2) -> simd_uint8)
        добавить("simd.simd_make_uint8(simd_uint3)", "simd_uint8", "simd.simd_make_uint8 as @Sendable (simd_uint3) -> simd_uint8", simd.simd_make_uint8 as @Sendable (simd_uint3) -> simd_uint8)
        добавить("simd.simd_make_uint8(simd_uint4)", "simd_uint8", "simd.simd_make_uint8 as @Sendable (simd_uint4) -> simd_uint8", simd.simd_make_uint8 as @Sendable (simd_uint4) -> simd_uint8)
        добавить("simd.simd_make_uint8(simd_uint4,simd_uint4)", "simd_uint8", "simd.simd_make_uint8 as @Sendable (simd_uint4, simd_uint4) -> simd_uint8", simd.simd_make_uint8 as @Sendable (simd_uint4, simd_uint4) -> simd_uint8)
        добавить("simd.simd_make_uint8(simd_uint8)", "simd_uint8", "simd.simd_make_uint8 as @Sendable (simd_uint8) -> simd_uint8", simd.simd_make_uint8 as @Sendable (simd_uint8) -> simd_uint8)
        добавить("simd.simd_make_ulong2(simd_ulong1)", "simd_ulong2", "simd.simd_make_ulong2 as @Sendable (simd_ulong1) -> simd_ulong2", simd.simd_make_ulong2 as @Sendable (simd_ulong1) -> simd_ulong2)
        добавить("simd.simd_make_ulong2(simd_ulong1,simd_ulong1)", "simd_ulong2", "simd.simd_make_ulong2 as @Sendable (simd_ulong1, simd_ulong1) -> simd_ulong2", simd.simd_make_ulong2 as @Sendable (simd_ulong1, simd_ulong1) -> simd_ulong2)
        добавить("simd.simd_make_ulong2(simd_ulong2)", "simd_ulong2", "simd.simd_make_ulong2 as @Sendable (simd_ulong2) -> simd_ulong2", simd.simd_make_ulong2 as @Sendable (simd_ulong2) -> simd_ulong2)
        добавить("simd.simd_make_ulong2(simd_ulong3)", "simd_ulong2", "simd.simd_make_ulong2 as @Sendable (simd_ulong3) -> simd_ulong2", simd.simd_make_ulong2 as @Sendable (simd_ulong3) -> simd_ulong2)
        добавить("simd.simd_make_ulong2(simd_ulong4)", "simd_ulong2", "simd.simd_make_ulong2 as @Sendable (simd_ulong4) -> simd_ulong2", simd.simd_make_ulong2 as @Sendable (simd_ulong4) -> simd_ulong2)
        добавить("simd.simd_make_ulong2(simd_ulong8)", "simd_ulong2", "simd.simd_make_ulong2 as @Sendable (simd_ulong8) -> simd_ulong2", simd.simd_make_ulong2 as @Sendable (simd_ulong8) -> simd_ulong2)
        добавить("simd.simd_make_ulong3(simd_ulong1)", "simd_ulong3", "simd.simd_make_ulong3 as @Sendable (simd_ulong1) -> simd_ulong3", simd.simd_make_ulong3 as @Sendable (simd_ulong1) -> simd_ulong3)
        добавить("simd.simd_make_ulong3(simd_ulong1,simd_ulong1,simd_ulong1)", "simd_ulong3", "simd.simd_make_ulong3 as @Sendable (simd_ulong1, simd_ulong1, simd_ulong1) -> simd_ulong3", simd.simd_make_ulong3 as @Sendable (simd_ulong1, simd_ulong1, simd_ulong1) -> simd_ulong3)
        добавить("simd.simd_make_ulong3(simd_ulong1,simd_ulong2)", "simd_ulong3", "simd.simd_make_ulong3 as @Sendable (simd_ulong1, simd_ulong2) -> simd_ulong3", simd.simd_make_ulong3 as @Sendable (simd_ulong1, simd_ulong2) -> simd_ulong3)
        добавить("simd.simd_make_ulong3(simd_ulong2)", "simd_ulong3", "simd.simd_make_ulong3 as @Sendable (simd_ulong2) -> simd_ulong3", simd.simd_make_ulong3 as @Sendable (simd_ulong2) -> simd_ulong3)
        добавить("simd.simd_make_ulong3(simd_ulong2,simd_ulong1)", "simd_ulong3", "simd.simd_make_ulong3 as @Sendable (simd_ulong2, simd_ulong1) -> simd_ulong3", simd.simd_make_ulong3 as @Sendable (simd_ulong2, simd_ulong1) -> simd_ulong3)
        добавить("simd.simd_make_ulong3(simd_ulong3)", "simd_ulong3", "simd.simd_make_ulong3 as @Sendable (simd_ulong3) -> simd_ulong3", simd.simd_make_ulong3 as @Sendable (simd_ulong3) -> simd_ulong3)
        добавить("simd.simd_make_ulong3(simd_ulong4)", "simd_ulong3", "simd.simd_make_ulong3 as @Sendable (simd_ulong4) -> simd_ulong3", simd.simd_make_ulong3 as @Sendable (simd_ulong4) -> simd_ulong3)
        добавить("simd.simd_make_ulong3(simd_ulong8)", "simd_ulong3", "simd.simd_make_ulong3 as @Sendable (simd_ulong8) -> simd_ulong3", simd.simd_make_ulong3 as @Sendable (simd_ulong8) -> simd_ulong3)
        добавить("simd.simd_make_ulong4(simd_ulong1)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong1) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong1) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong1,simd_ulong1,simd_ulong1,simd_ulong1)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong1, simd_ulong1, simd_ulong1, simd_ulong1) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong1, simd_ulong1, simd_ulong1, simd_ulong1) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong1,simd_ulong1,simd_ulong2)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong1, simd_ulong1, simd_ulong2) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong1, simd_ulong1, simd_ulong2) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong1,simd_ulong2,simd_ulong1)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong1, simd_ulong2, simd_ulong1) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong1, simd_ulong2, simd_ulong1) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong1,simd_ulong3)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong1, simd_ulong3) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong1, simd_ulong3) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong2)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong2) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong2) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong2,simd_ulong1,simd_ulong1)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong2, simd_ulong1, simd_ulong1) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong2, simd_ulong1, simd_ulong1) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong2,simd_ulong2)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong2, simd_ulong2) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong2, simd_ulong2) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong3)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong3) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong3) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong3,simd_ulong1)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong3, simd_ulong1) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong3, simd_ulong1) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong4)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong4) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong4) -> simd_ulong4)
        добавить("simd.simd_make_ulong4(simd_ulong8)", "simd_ulong4", "simd.simd_make_ulong4 as @Sendable (simd_ulong8) -> simd_ulong4", simd.simd_make_ulong4 as @Sendable (simd_ulong8) -> simd_ulong4)
        добавить("simd.simd_make_ulong8(simd_ulong1)", "simd_ulong8", "simd.simd_make_ulong8 as @Sendable (simd_ulong1) -> simd_ulong8", simd.simd_make_ulong8 as @Sendable (simd_ulong1) -> simd_ulong8)
    }

    private mutating func часть2496() {
        добавить("simd.simd_make_ulong8(simd_ulong2)", "simd_ulong8", "simd.simd_make_ulong8 as @Sendable (simd_ulong2) -> simd_ulong8", simd.simd_make_ulong8 as @Sendable (simd_ulong2) -> simd_ulong8)
        добавить("simd.simd_make_ulong8(simd_ulong3)", "simd_ulong8", "simd.simd_make_ulong8 as @Sendable (simd_ulong3) -> simd_ulong8", simd.simd_make_ulong8 as @Sendable (simd_ulong3) -> simd_ulong8)
        добавить("simd.simd_make_ulong8(simd_ulong4)", "simd_ulong8", "simd.simd_make_ulong8 as @Sendable (simd_ulong4) -> simd_ulong8", simd.simd_make_ulong8 as @Sendable (simd_ulong4) -> simd_ulong8)
        добавить("simd.simd_make_ulong8(simd_ulong4,simd_ulong4)", "simd_ulong8", "simd.simd_make_ulong8 as @Sendable (simd_ulong4, simd_ulong4) -> simd_ulong8", simd.simd_make_ulong8 as @Sendable (simd_ulong4, simd_ulong4) -> simd_ulong8)
        добавить("simd.simd_make_ulong8(simd_ulong8)", "simd_ulong8", "simd.simd_make_ulong8 as @Sendable (simd_ulong8) -> simd_ulong8", simd.simd_make_ulong8 as @Sendable (simd_ulong8) -> simd_ulong8)
        добавить("simd.simd_make_ushort16(UInt16)", "simd_ushort16", "simd.simd_make_ushort16 as @Sendable (UInt16) -> simd_ushort16", simd.simd_make_ushort16 as @Sendable (UInt16) -> simd_ushort16)
        добавить("simd.simd_make_ushort16(simd_ushort16)", "simd_ushort16", "simd.simd_make_ushort16 as @Sendable (simd_ushort16) -> simd_ushort16", simd.simd_make_ushort16 as @Sendable (simd_ushort16) -> simd_ushort16)
        добавить("simd.simd_make_ushort16(simd_ushort2)", "simd_ushort16", "simd.simd_make_ushort16 as @Sendable (simd_ushort2) -> simd_ushort16", simd.simd_make_ushort16 as @Sendable (simd_ushort2) -> simd_ushort16)
        добавить("simd.simd_make_ushort16(simd_ushort3)", "simd_ushort16", "simd.simd_make_ushort16 as @Sendable (simd_ushort3) -> simd_ushort16", simd.simd_make_ushort16 as @Sendable (simd_ushort3) -> simd_ushort16)
        добавить("simd.simd_make_ushort16(simd_ushort32)", "simd_ushort16", "simd.simd_make_ushort16 as @Sendable (simd_ushort32) -> simd_ushort16", simd.simd_make_ushort16 as @Sendable (simd_ushort32) -> simd_ushort16)
        добавить("simd.simd_make_ushort16(simd_ushort4)", "simd_ushort16", "simd.simd_make_ushort16 as @Sendable (simd_ushort4) -> simd_ushort16", simd.simd_make_ushort16 as @Sendable (simd_ushort4) -> simd_ushort16)
        добавить("simd.simd_make_ushort16(simd_ushort8)", "simd_ushort16", "simd.simd_make_ushort16 as @Sendable (simd_ushort8) -> simd_ushort16", simd.simd_make_ushort16 as @Sendable (simd_ushort8) -> simd_ushort16)
        добавить("simd.simd_make_ushort16(simd_ushort8,simd_ushort8)", "simd_ushort16", "simd.simd_make_ushort16 as @Sendable (simd_ushort8, simd_ushort8) -> simd_ushort16", simd.simd_make_ushort16 as @Sendable (simd_ushort8, simd_ushort8) -> simd_ushort16)
        добавить("simd.simd_make_ushort2(UInt16)", "simd_ushort2", "simd.simd_make_ushort2 as @Sendable (UInt16) -> simd_ushort2", simd.simd_make_ushort2 as @Sendable (UInt16) -> simd_ushort2)
        добавить("simd.simd_make_ushort2(UInt16,UInt16)", "simd_ushort2", "simd.simd_make_ushort2 as @Sendable (UInt16, UInt16) -> simd_ushort2", simd.simd_make_ushort2 as @Sendable (UInt16, UInt16) -> simd_ushort2)
        добавить("simd.simd_make_ushort2(simd_ushort16)", "simd_ushort2", "simd.simd_make_ushort2 as @Sendable (simd_ushort16) -> simd_ushort2", simd.simd_make_ushort2 as @Sendable (simd_ushort16) -> simd_ushort2)
        добавить("simd.simd_make_ushort2(simd_ushort2)", "simd_ushort2", "simd.simd_make_ushort2 as @Sendable (simd_ushort2) -> simd_ushort2", simd.simd_make_ushort2 as @Sendable (simd_ushort2) -> simd_ushort2)
        добавить("simd.simd_make_ushort2(simd_ushort3)", "simd_ushort2", "simd.simd_make_ushort2 as @Sendable (simd_ushort3) -> simd_ushort2", simd.simd_make_ushort2 as @Sendable (simd_ushort3) -> simd_ushort2)
        добавить("simd.simd_make_ushort2(simd_ushort32)", "simd_ushort2", "simd.simd_make_ushort2 as @Sendable (simd_ushort32) -> simd_ushort2", simd.simd_make_ushort2 as @Sendable (simd_ushort32) -> simd_ushort2)
        добавить("simd.simd_make_ushort2(simd_ushort4)", "simd_ushort2", "simd.simd_make_ushort2 as @Sendable (simd_ushort4) -> simd_ushort2", simd.simd_make_ushort2 as @Sendable (simd_ushort4) -> simd_ushort2)
        добавить("simd.simd_make_ushort2(simd_ushort8)", "simd_ushort2", "simd.simd_make_ushort2 as @Sendable (simd_ushort8) -> simd_ushort2", simd.simd_make_ushort2 as @Sendable (simd_ushort8) -> simd_ushort2)
        добавить("simd.simd_make_ushort3(UInt16)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (UInt16) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (UInt16) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(UInt16,UInt16,UInt16)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (UInt16, UInt16, UInt16) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (UInt16, UInt16, UInt16) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(UInt16,simd_ushort2)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (UInt16, simd_ushort2) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (UInt16, simd_ushort2) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(simd_ushort16)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (simd_ushort16) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (simd_ushort16) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(simd_ushort2)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (simd_ushort2) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (simd_ushort2) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(simd_ushort2,UInt16)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (simd_ushort2, UInt16) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (simd_ushort2, UInt16) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(simd_ushort3)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (simd_ushort3) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (simd_ushort3) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(simd_ushort32)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (simd_ushort32) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (simd_ushort32) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(simd_ushort4)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (simd_ushort4) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (simd_ushort4) -> simd_ushort3)
        добавить("simd.simd_make_ushort3(simd_ushort8)", "simd_ushort3", "simd.simd_make_ushort3 as @Sendable (simd_ushort8) -> simd_ushort3", simd.simd_make_ushort3 as @Sendable (simd_ushort8) -> simd_ushort3)
        добавить("simd.simd_make_ushort32(UInt16)", "simd_ushort32", "simd.simd_make_ushort32 as @Sendable (UInt16) -> simd_ushort32", simd.simd_make_ushort32 as @Sendable (UInt16) -> simd_ushort32)
        добавить("simd.simd_make_ushort32(simd_ushort16)", "simd_ushort32", "simd.simd_make_ushort32 as @Sendable (simd_ushort16) -> simd_ushort32", simd.simd_make_ushort32 as @Sendable (simd_ushort16) -> simd_ushort32)
        добавить("simd.simd_make_ushort32(simd_ushort16,simd_ushort16)", "simd_ushort32", "simd.simd_make_ushort32 as @Sendable (simd_ushort16, simd_ushort16) -> simd_ushort32", simd.simd_make_ushort32 as @Sendable (simd_ushort16, simd_ushort16) -> simd_ushort32)
        добавить("simd.simd_make_ushort32(simd_ushort2)", "simd_ushort32", "simd.simd_make_ushort32 as @Sendable (simd_ushort2) -> simd_ushort32", simd.simd_make_ushort32 as @Sendable (simd_ushort2) -> simd_ushort32)
        добавить("simd.simd_make_ushort32(simd_ushort3)", "simd_ushort32", "simd.simd_make_ushort32 as @Sendable (simd_ushort3) -> simd_ushort32", simd.simd_make_ushort32 as @Sendable (simd_ushort3) -> simd_ushort32)
        добавить("simd.simd_make_ushort32(simd_ushort32)", "simd_ushort32", "simd.simd_make_ushort32 as @Sendable (simd_ushort32) -> simd_ushort32", simd.simd_make_ushort32 as @Sendable (simd_ushort32) -> simd_ushort32)
        добавить("simd.simd_make_ushort32(simd_ushort4)", "simd_ushort32", "simd.simd_make_ushort32 as @Sendable (simd_ushort4) -> simd_ushort32", simd.simd_make_ushort32 as @Sendable (simd_ushort4) -> simd_ushort32)
        добавить("simd.simd_make_ushort32(simd_ushort8)", "simd_ushort32", "simd.simd_make_ushort32 as @Sendable (simd_ushort8) -> simd_ushort32", simd.simd_make_ushort32 as @Sendable (simd_ushort8) -> simd_ushort32)
        добавить("simd.simd_make_ushort4(UInt16)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (UInt16) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (UInt16) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(UInt16,UInt16,UInt16,UInt16)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (UInt16, UInt16, UInt16, UInt16) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (UInt16, UInt16, UInt16, UInt16) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(UInt16,UInt16,simd_ushort2)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (UInt16, UInt16, simd_ushort2) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (UInt16, UInt16, simd_ushort2) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(UInt16,simd_ushort2,UInt16)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (UInt16, simd_ushort2, UInt16) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (UInt16, simd_ushort2, UInt16) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(UInt16,simd_ushort3)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (UInt16, simd_ushort3) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (UInt16, simd_ushort3) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(simd_ushort16)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort16) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort16) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(simd_ushort2)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort2) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort2) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(simd_ushort2,UInt16,UInt16)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort2, UInt16, UInt16) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort2, UInt16, UInt16) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(simd_ushort2,simd_ushort2)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort2, simd_ushort2) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort2, simd_ushort2) -> simd_ushort4)
    }

    private mutating func часть2544() {
        добавить("simd.simd_make_ushort4(simd_ushort3)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort3) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort3) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(simd_ushort3,UInt16)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort3, UInt16) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort3, UInt16) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(simd_ushort32)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort32) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort32) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(simd_ushort4)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort4) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort4) -> simd_ushort4)
        добавить("simd.simd_make_ushort4(simd_ushort8)", "simd_ushort4", "simd.simd_make_ushort4 as @Sendable (simd_ushort8) -> simd_ushort4", simd.simd_make_ushort4 as @Sendable (simd_ushort8) -> simd_ushort4)
        добавить("simd.simd_make_ushort8(UInt16)", "simd_ushort8", "simd.simd_make_ushort8 as @Sendable (UInt16) -> simd_ushort8", simd.simd_make_ushort8 as @Sendable (UInt16) -> simd_ushort8)
        добавить("simd.simd_make_ushort8(simd_ushort16)", "simd_ushort8", "simd.simd_make_ushort8 as @Sendable (simd_ushort16) -> simd_ushort8", simd.simd_make_ushort8 as @Sendable (simd_ushort16) -> simd_ushort8)
        добавить("simd.simd_make_ushort8(simd_ushort2)", "simd_ushort8", "simd.simd_make_ushort8 as @Sendable (simd_ushort2) -> simd_ushort8", simd.simd_make_ushort8 as @Sendable (simd_ushort2) -> simd_ushort8)
        добавить("simd.simd_make_ushort8(simd_ushort3)", "simd_ushort8", "simd.simd_make_ushort8 as @Sendable (simd_ushort3) -> simd_ushort8", simd.simd_make_ushort8 as @Sendable (simd_ushort3) -> simd_ushort8)
        добавить("simd.simd_make_ushort8(simd_ushort32)", "simd_ushort8", "simd.simd_make_ushort8 as @Sendable (simd_ushort32) -> simd_ushort8", simd.simd_make_ushort8 as @Sendable (simd_ushort32) -> simd_ushort8)
        добавить("simd.simd_make_ushort8(simd_ushort4)", "simd_ushort8", "simd.simd_make_ushort8 as @Sendable (simd_ushort4) -> simd_ushort8", simd.simd_make_ushort8 as @Sendable (simd_ushort4) -> simd_ushort8)
        добавить("simd.simd_make_ushort8(simd_ushort4,simd_ushort4)", "simd_ushort8", "simd.simd_make_ushort8 as @Sendable (simd_ushort4, simd_ushort4) -> simd_ushort8", simd.simd_make_ushort8 as @Sendable (simd_ushort4, simd_ushort4) -> simd_ushort8)
        добавить("simd.simd_make_ushort8(simd_ushort8)", "simd_ushort8", "simd.simd_make_ushort8 as @Sendable (simd_ushort8) -> simd_ushort8", simd.simd_make_ushort8 as @Sendable (simd_ushort8) -> simd_ushort8)
        добавить("simd.simd_max(Double,Double)", "Double", "simd.simd_max as @Sendable (Double, Double) -> Double", simd.simd_max as @Sendable (Double, Double) -> Double)
        добавить("simd.simd_max(Float,Float)", "Float", "simd.simd_max as @Sendable (Float, Float) -> Float", simd.simd_max as @Sendable (Float, Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_max(Float16,Float16)", "Float16", "simd.simd_max as @Sendable (Float16, Float16) -> Float16", simd.simd_max as @Sendable (Float16, Float16) -> Float16)
        #endif
        добавить("simd.simd_max(simd_char16,simd_char16)", "simd_char16", "simd.simd_max as @Sendable (simd_char16, simd_char16) -> simd_char16", simd.simd_max as @Sendable (simd_char16, simd_char16) -> simd_char16)
        добавить("simd.simd_max(simd_char2,simd_char2)", "simd_char2", "simd.simd_max as @Sendable (simd_char2, simd_char2) -> simd_char2", simd.simd_max as @Sendable (simd_char2, simd_char2) -> simd_char2)
        добавить("simd.simd_max(simd_char3,simd_char3)", "simd_char3", "simd.simd_max as @Sendable (simd_char3, simd_char3) -> simd_char3", simd.simd_max as @Sendable (simd_char3, simd_char3) -> simd_char3)
        добавить("simd.simd_max(simd_char32,simd_char32)", "simd_char32", "simd.simd_max as @Sendable (simd_char32, simd_char32) -> simd_char32", simd.simd_max as @Sendable (simd_char32, simd_char32) -> simd_char32)
        добавить("simd.simd_max(simd_char4,simd_char4)", "simd_char4", "simd.simd_max as @Sendable (simd_char4, simd_char4) -> simd_char4", simd.simd_max as @Sendable (simd_char4, simd_char4) -> simd_char4)
        добавить("simd.simd_max(simd_char64,simd_char64)", "simd_char64", "simd.simd_max as @Sendable (simd_char64, simd_char64) -> simd_char64", simd.simd_max as @Sendable (simd_char64, simd_char64) -> simd_char64)
        добавить("simd.simd_max(simd_char8,simd_char8)", "simd_char8", "simd.simd_max as @Sendable (simd_char8, simd_char8) -> simd_char8", simd.simd_max as @Sendable (simd_char8, simd_char8) -> simd_char8)
        добавить("simd.simd_max(simd_double2,simd_double2)", "simd_double2", "simd.simd_max as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.simd_max as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.simd_max(simd_double3,simd_double3)", "simd_double3", "simd.simd_max as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.simd_max as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.simd_max(simd_double4,simd_double4)", "simd_double4", "simd.simd_max as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.simd_max as @Sendable (simd_double4, simd_double4) -> simd_double4)
        добавить("simd.simd_max(simd_double8,simd_double8)", "simd_double8", "simd.simd_max as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.simd_max as @Sendable (simd_double8, simd_double8) -> simd_double8)
        добавить("simd.simd_max(simd_float16,simd_float16)", "simd_float16", "simd.simd_max as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.simd_max as @Sendable (simd_float16, simd_float16) -> simd_float16)
        добавить("simd.simd_max(simd_float2,simd_float2)", "simd_float2", "simd.simd_max as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.simd_max as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.simd_max(simd_float3,simd_float3)", "simd_float3", "simd.simd_max as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.simd_max as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.simd_max(simd_float4,simd_float4)", "simd_float4", "simd.simd_max as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.simd_max as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.simd_max(simd_float8,simd_float8)", "simd_float8", "simd.simd_max as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.simd_max as @Sendable (simd_float8, simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_max(simd_half16,simd_half16)", "simd_half16", "simd.simd_max as @Sendable (simd_half16, simd_half16) -> simd_half16", simd.simd_max as @Sendable (simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_max(simd_half2,simd_half2)", "simd_half2", "simd.simd_max as @Sendable (simd_half2, simd_half2) -> simd_half2", simd.simd_max as @Sendable (simd_half2, simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_max(simd_half3,simd_half3)", "simd_half3", "simd.simd_max as @Sendable (simd_half3, simd_half3) -> simd_half3", simd.simd_max as @Sendable (simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_max(simd_half32,simd_half32)", "simd_half32", "simd.simd_max as @Sendable (simd_half32, simd_half32) -> simd_half32", simd.simd_max as @Sendable (simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_max(simd_half4,simd_half4)", "simd_half4", "simd.simd_max as @Sendable (simd_half4, simd_half4) -> simd_half4", simd.simd_max as @Sendable (simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_max(simd_half8,simd_half8)", "simd_half8", "simd.simd_max as @Sendable (simd_half8, simd_half8) -> simd_half8", simd.simd_max as @Sendable (simd_half8, simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_max(simd_int16,simd_int16)", "simd_int16", "simd.simd_max as @Sendable (simd_int16, simd_int16) -> simd_int16", simd.simd_max as @Sendable (simd_int16, simd_int16) -> simd_int16)
        добавить("simd.simd_max(simd_int2,simd_int2)", "simd_int2", "simd.simd_max as @Sendable (simd_int2, simd_int2) -> simd_int2", simd.simd_max as @Sendable (simd_int2, simd_int2) -> simd_int2)
        добавить("simd.simd_max(simd_int3,simd_int3)", "simd_int3", "simd.simd_max as @Sendable (simd_int3, simd_int3) -> simd_int3", simd.simd_max as @Sendable (simd_int3, simd_int3) -> simd_int3)
        добавить("simd.simd_max(simd_int4,simd_int4)", "simd_int4", "simd.simd_max as @Sendable (simd_int4, simd_int4) -> simd_int4", simd.simd_max as @Sendable (simd_int4, simd_int4) -> simd_int4)
        добавить("simd.simd_max(simd_int8,simd_int8)", "simd_int8", "simd.simd_max as @Sendable (simd_int8, simd_int8) -> simd_int8", simd.simd_max as @Sendable (simd_int8, simd_int8) -> simd_int8)
        добавить("simd.simd_max(simd_long2,simd_long2)", "simd_long2", "simd.simd_max as @Sendable (simd_long2, simd_long2) -> simd_long2", simd.simd_max as @Sendable (simd_long2, simd_long2) -> simd_long2)
        добавить("simd.simd_max(simd_long3,simd_long3)", "simd_long3", "simd.simd_max as @Sendable (simd_long3, simd_long3) -> simd_long3", simd.simd_max as @Sendable (simd_long3, simd_long3) -> simd_long3)
        добавить("simd.simd_max(simd_long4,simd_long4)", "simd_long4", "simd.simd_max as @Sendable (simd_long4, simd_long4) -> simd_long4", simd.simd_max as @Sendable (simd_long4, simd_long4) -> simd_long4)
        добавить("simd.simd_max(simd_long8,simd_long8)", "simd_long8", "simd.simd_max as @Sendable (simd_long8, simd_long8) -> simd_long8", simd.simd_max as @Sendable (simd_long8, simd_long8) -> simd_long8)
        добавить("simd.simd_max(simd_short16,simd_short16)", "simd_short16", "simd.simd_max as @Sendable (simd_short16, simd_short16) -> simd_short16", simd.simd_max as @Sendable (simd_short16, simd_short16) -> simd_short16)
    }

    private mutating func часть2592() {
        добавить("simd.simd_max(simd_short2,simd_short2)", "simd_short2", "simd.simd_max as @Sendable (simd_short2, simd_short2) -> simd_short2", simd.simd_max as @Sendable (simd_short2, simd_short2) -> simd_short2)
        добавить("simd.simd_max(simd_short3,simd_short3)", "simd_short3", "simd.simd_max as @Sendable (simd_short3, simd_short3) -> simd_short3", simd.simd_max as @Sendable (simd_short3, simd_short3) -> simd_short3)
        добавить("simd.simd_max(simd_short32,simd_short32)", "simd_short32", "simd.simd_max as @Sendable (simd_short32, simd_short32) -> simd_short32", simd.simd_max as @Sendable (simd_short32, simd_short32) -> simd_short32)
        добавить("simd.simd_max(simd_short4,simd_short4)", "simd_short4", "simd.simd_max as @Sendable (simd_short4, simd_short4) -> simd_short4", simd.simd_max as @Sendable (simd_short4, simd_short4) -> simd_short4)
        добавить("simd.simd_max(simd_short8,simd_short8)", "simd_short8", "simd.simd_max as @Sendable (simd_short8, simd_short8) -> simd_short8", simd.simd_max as @Sendable (simd_short8, simd_short8) -> simd_short8)
        добавить("simd.simd_max(simd_uchar16,simd_uchar16)", "simd_uchar16", "simd.simd_max as @Sendable (simd_uchar16, simd_uchar16) -> simd_uchar16", simd.simd_max as @Sendable (simd_uchar16, simd_uchar16) -> simd_uchar16)
        добавить("simd.simd_max(simd_uchar2,simd_uchar2)", "simd_uchar2", "simd.simd_max as @Sendable (simd_uchar2, simd_uchar2) -> simd_uchar2", simd.simd_max as @Sendable (simd_uchar2, simd_uchar2) -> simd_uchar2)
        добавить("simd.simd_max(simd_uchar3,simd_uchar3)", "simd_uchar3", "simd.simd_max as @Sendable (simd_uchar3, simd_uchar3) -> simd_uchar3", simd.simd_max as @Sendable (simd_uchar3, simd_uchar3) -> simd_uchar3)
        добавить("simd.simd_max(simd_uchar32,simd_uchar32)", "simd_uchar32", "simd.simd_max as @Sendable (simd_uchar32, simd_uchar32) -> simd_uchar32", simd.simd_max as @Sendable (simd_uchar32, simd_uchar32) -> simd_uchar32)
        добавить("simd.simd_max(simd_uchar4,simd_uchar4)", "simd_uchar4", "simd.simd_max as @Sendable (simd_uchar4, simd_uchar4) -> simd_uchar4", simd.simd_max as @Sendable (simd_uchar4, simd_uchar4) -> simd_uchar4)
        добавить("simd.simd_max(simd_uchar64,simd_uchar64)", "simd_uchar64", "simd.simd_max as @Sendable (simd_uchar64, simd_uchar64) -> simd_uchar64", simd.simd_max as @Sendable (simd_uchar64, simd_uchar64) -> simd_uchar64)
        добавить("simd.simd_max(simd_uchar8,simd_uchar8)", "simd_uchar8", "simd.simd_max as @Sendable (simd_uchar8, simd_uchar8) -> simd_uchar8", simd.simd_max as @Sendable (simd_uchar8, simd_uchar8) -> simd_uchar8)
        добавить("simd.simd_max(simd_uint16,simd_uint16)", "simd_uint16", "simd.simd_max as @Sendable (simd_uint16, simd_uint16) -> simd_uint16", simd.simd_max as @Sendable (simd_uint16, simd_uint16) -> simd_uint16)
        добавить("simd.simd_max(simd_uint2,simd_uint2)", "simd_uint2", "simd.simd_max as @Sendable (simd_uint2, simd_uint2) -> simd_uint2", simd.simd_max as @Sendable (simd_uint2, simd_uint2) -> simd_uint2)
        добавить("simd.simd_max(simd_uint3,simd_uint3)", "simd_uint3", "simd.simd_max as @Sendable (simd_uint3, simd_uint3) -> simd_uint3", simd.simd_max as @Sendable (simd_uint3, simd_uint3) -> simd_uint3)
        добавить("simd.simd_max(simd_uint4,simd_uint4)", "simd_uint4", "simd.simd_max as @Sendable (simd_uint4, simd_uint4) -> simd_uint4", simd.simd_max as @Sendable (simd_uint4, simd_uint4) -> simd_uint4)
        добавить("simd.simd_max(simd_uint8,simd_uint8)", "simd_uint8", "simd.simd_max as @Sendable (simd_uint8, simd_uint8) -> simd_uint8", simd.simd_max as @Sendable (simd_uint8, simd_uint8) -> simd_uint8)
        добавить("simd.simd_max(simd_ulong2,simd_ulong2)", "simd_ulong2", "simd.simd_max as @Sendable (simd_ulong2, simd_ulong2) -> simd_ulong2", simd.simd_max as @Sendable (simd_ulong2, simd_ulong2) -> simd_ulong2)
        добавить("simd.simd_max(simd_ulong3,simd_ulong3)", "simd_ulong3", "simd.simd_max as @Sendable (simd_ulong3, simd_ulong3) -> simd_ulong3", simd.simd_max as @Sendable (simd_ulong3, simd_ulong3) -> simd_ulong3)
        добавить("simd.simd_max(simd_ulong4,simd_ulong4)", "simd_ulong4", "simd.simd_max as @Sendable (simd_ulong4, simd_ulong4) -> simd_ulong4", simd.simd_max as @Sendable (simd_ulong4, simd_ulong4) -> simd_ulong4)
        добавить("simd.simd_max(simd_ulong8,simd_ulong8)", "simd_ulong8", "simd.simd_max as @Sendable (simd_ulong8, simd_ulong8) -> simd_ulong8", simd.simd_max as @Sendable (simd_ulong8, simd_ulong8) -> simd_ulong8)
        добавить("simd.simd_max(simd_ushort16,simd_ushort16)", "simd_ushort16", "simd.simd_max as @Sendable (simd_ushort16, simd_ushort16) -> simd_ushort16", simd.simd_max as @Sendable (simd_ushort16, simd_ushort16) -> simd_ushort16)
        добавить("simd.simd_max(simd_ushort2,simd_ushort2)", "simd_ushort2", "simd.simd_max as @Sendable (simd_ushort2, simd_ushort2) -> simd_ushort2", simd.simd_max as @Sendable (simd_ushort2, simd_ushort2) -> simd_ushort2)
        добавить("simd.simd_max(simd_ushort3,simd_ushort3)", "simd_ushort3", "simd.simd_max as @Sendable (simd_ushort3, simd_ushort3) -> simd_ushort3", simd.simd_max as @Sendable (simd_ushort3, simd_ushort3) -> simd_ushort3)
        добавить("simd.simd_max(simd_ushort32,simd_ushort32)", "simd_ushort32", "simd.simd_max as @Sendable (simd_ushort32, simd_ushort32) -> simd_ushort32", simd.simd_max as @Sendable (simd_ushort32, simd_ushort32) -> simd_ushort32)
        добавить("simd.simd_max(simd_ushort4,simd_ushort4)", "simd_ushort4", "simd.simd_max as @Sendable (simd_ushort4, simd_ushort4) -> simd_ushort4", simd.simd_max as @Sendable (simd_ushort4, simd_ushort4) -> simd_ushort4)
        добавить("simd.simd_max(simd_ushort8,simd_ushort8)", "simd_ushort8", "simd.simd_max as @Sendable (simd_ushort8, simd_ushort8) -> simd_ushort8", simd.simd_max as @Sendable (simd_ushort8, simd_ushort8) -> simd_ushort8)
        добавить("simd.simd_min(Double,Double)", "Double", "simd.simd_min as @Sendable (Double, Double) -> Double", simd.simd_min as @Sendable (Double, Double) -> Double)
        добавить("simd.simd_min(Float,Float)", "Float", "simd.simd_min as @Sendable (Float, Float) -> Float", simd.simd_min as @Sendable (Float, Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_min(Float16,Float16)", "Float16", "simd.simd_min as @Sendable (Float16, Float16) -> Float16", simd.simd_min as @Sendable (Float16, Float16) -> Float16)
        #endif
        добавить("simd.simd_min(simd_char16,simd_char16)", "simd_char16", "simd.simd_min as @Sendable (simd_char16, simd_char16) -> simd_char16", simd.simd_min as @Sendable (simd_char16, simd_char16) -> simd_char16)
        добавить("simd.simd_min(simd_char2,simd_char2)", "simd_char2", "simd.simd_min as @Sendable (simd_char2, simd_char2) -> simd_char2", simd.simd_min as @Sendable (simd_char2, simd_char2) -> simd_char2)
        добавить("simd.simd_min(simd_char3,simd_char3)", "simd_char3", "simd.simd_min as @Sendable (simd_char3, simd_char3) -> simd_char3", simd.simd_min as @Sendable (simd_char3, simd_char3) -> simd_char3)
        добавить("simd.simd_min(simd_char32,simd_char32)", "simd_char32", "simd.simd_min as @Sendable (simd_char32, simd_char32) -> simd_char32", simd.simd_min as @Sendable (simd_char32, simd_char32) -> simd_char32)
        добавить("simd.simd_min(simd_char4,simd_char4)", "simd_char4", "simd.simd_min as @Sendable (simd_char4, simd_char4) -> simd_char4", simd.simd_min as @Sendable (simd_char4, simd_char4) -> simd_char4)
        добавить("simd.simd_min(simd_char64,simd_char64)", "simd_char64", "simd.simd_min as @Sendable (simd_char64, simd_char64) -> simd_char64", simd.simd_min as @Sendable (simd_char64, simd_char64) -> simd_char64)
        добавить("simd.simd_min(simd_char8,simd_char8)", "simd_char8", "simd.simd_min as @Sendable (simd_char8, simd_char8) -> simd_char8", simd.simd_min as @Sendable (simd_char8, simd_char8) -> simd_char8)
        добавить("simd.simd_min(simd_double2,simd_double2)", "simd_double2", "simd.simd_min as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.simd_min as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.simd_min(simd_double3,simd_double3)", "simd_double3", "simd.simd_min as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.simd_min as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.simd_min(simd_double4,simd_double4)", "simd_double4", "simd.simd_min as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.simd_min as @Sendable (simd_double4, simd_double4) -> simd_double4)
        добавить("simd.simd_min(simd_double8,simd_double8)", "simd_double8", "simd.simd_min as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.simd_min as @Sendable (simd_double8, simd_double8) -> simd_double8)
        добавить("simd.simd_min(simd_float16,simd_float16)", "simd_float16", "simd.simd_min as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.simd_min as @Sendable (simd_float16, simd_float16) -> simd_float16)
        добавить("simd.simd_min(simd_float2,simd_float2)", "simd_float2", "simd.simd_min as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.simd_min as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.simd_min(simd_float3,simd_float3)", "simd_float3", "simd.simd_min as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.simd_min as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.simd_min(simd_float4,simd_float4)", "simd_float4", "simd.simd_min as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.simd_min as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.simd_min(simd_float8,simd_float8)", "simd_float8", "simd.simd_min as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.simd_min as @Sendable (simd_float8, simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_min(simd_half16,simd_half16)", "simd_half16", "simd.simd_min as @Sendable (simd_half16, simd_half16) -> simd_half16", simd.simd_min as @Sendable (simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_min(simd_half2,simd_half2)", "simd_half2", "simd.simd_min as @Sendable (simd_half2, simd_half2) -> simd_half2", simd.simd_min as @Sendable (simd_half2, simd_half2) -> simd_half2)
        #endif
    }

    private mutating func часть2640() {
        #if arch(arm64)
        добавить("simd.simd_min(simd_half3,simd_half3)", "simd_half3", "simd.simd_min as @Sendable (simd_half3, simd_half3) -> simd_half3", simd.simd_min as @Sendable (simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_min(simd_half32,simd_half32)", "simd_half32", "simd.simd_min as @Sendable (simd_half32, simd_half32) -> simd_half32", simd.simd_min as @Sendable (simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_min(simd_half4,simd_half4)", "simd_half4", "simd.simd_min as @Sendable (simd_half4, simd_half4) -> simd_half4", simd.simd_min as @Sendable (simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_min(simd_half8,simd_half8)", "simd_half8", "simd.simd_min as @Sendable (simd_half8, simd_half8) -> simd_half8", simd.simd_min as @Sendable (simd_half8, simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_min(simd_int16,simd_int16)", "simd_int16", "simd.simd_min as @Sendable (simd_int16, simd_int16) -> simd_int16", simd.simd_min as @Sendable (simd_int16, simd_int16) -> simd_int16)
        добавить("simd.simd_min(simd_int2,simd_int2)", "simd_int2", "simd.simd_min as @Sendable (simd_int2, simd_int2) -> simd_int2", simd.simd_min as @Sendable (simd_int2, simd_int2) -> simd_int2)
        добавить("simd.simd_min(simd_int3,simd_int3)", "simd_int3", "simd.simd_min as @Sendable (simd_int3, simd_int3) -> simd_int3", simd.simd_min as @Sendable (simd_int3, simd_int3) -> simd_int3)
        добавить("simd.simd_min(simd_int4,simd_int4)", "simd_int4", "simd.simd_min as @Sendable (simd_int4, simd_int4) -> simd_int4", simd.simd_min as @Sendable (simd_int4, simd_int4) -> simd_int4)
        добавить("simd.simd_min(simd_int8,simd_int8)", "simd_int8", "simd.simd_min as @Sendable (simd_int8, simd_int8) -> simd_int8", simd.simd_min as @Sendable (simd_int8, simd_int8) -> simd_int8)
        добавить("simd.simd_min(simd_long2,simd_long2)", "simd_long2", "simd.simd_min as @Sendable (simd_long2, simd_long2) -> simd_long2", simd.simd_min as @Sendable (simd_long2, simd_long2) -> simd_long2)
        добавить("simd.simd_min(simd_long3,simd_long3)", "simd_long3", "simd.simd_min as @Sendable (simd_long3, simd_long3) -> simd_long3", simd.simd_min as @Sendable (simd_long3, simd_long3) -> simd_long3)
        добавить("simd.simd_min(simd_long4,simd_long4)", "simd_long4", "simd.simd_min as @Sendable (simd_long4, simd_long4) -> simd_long4", simd.simd_min as @Sendable (simd_long4, simd_long4) -> simd_long4)
        добавить("simd.simd_min(simd_long8,simd_long8)", "simd_long8", "simd.simd_min as @Sendable (simd_long8, simd_long8) -> simd_long8", simd.simd_min as @Sendable (simd_long8, simd_long8) -> simd_long8)
        добавить("simd.simd_min(simd_short16,simd_short16)", "simd_short16", "simd.simd_min as @Sendable (simd_short16, simd_short16) -> simd_short16", simd.simd_min as @Sendable (simd_short16, simd_short16) -> simd_short16)
        добавить("simd.simd_min(simd_short2,simd_short2)", "simd_short2", "simd.simd_min as @Sendable (simd_short2, simd_short2) -> simd_short2", simd.simd_min as @Sendable (simd_short2, simd_short2) -> simd_short2)
        добавить("simd.simd_min(simd_short3,simd_short3)", "simd_short3", "simd.simd_min as @Sendable (simd_short3, simd_short3) -> simd_short3", simd.simd_min as @Sendable (simd_short3, simd_short3) -> simd_short3)
        добавить("simd.simd_min(simd_short32,simd_short32)", "simd_short32", "simd.simd_min as @Sendable (simd_short32, simd_short32) -> simd_short32", simd.simd_min as @Sendable (simd_short32, simd_short32) -> simd_short32)
        добавить("simd.simd_min(simd_short4,simd_short4)", "simd_short4", "simd.simd_min as @Sendable (simd_short4, simd_short4) -> simd_short4", simd.simd_min as @Sendable (simd_short4, simd_short4) -> simd_short4)
        добавить("simd.simd_min(simd_short8,simd_short8)", "simd_short8", "simd.simd_min as @Sendable (simd_short8, simd_short8) -> simd_short8", simd.simd_min as @Sendable (simd_short8, simd_short8) -> simd_short8)
        добавить("simd.simd_min(simd_uchar16,simd_uchar16)", "simd_uchar16", "simd.simd_min as @Sendable (simd_uchar16, simd_uchar16) -> simd_uchar16", simd.simd_min as @Sendable (simd_uchar16, simd_uchar16) -> simd_uchar16)
        добавить("simd.simd_min(simd_uchar2,simd_uchar2)", "simd_uchar2", "simd.simd_min as @Sendable (simd_uchar2, simd_uchar2) -> simd_uchar2", simd.simd_min as @Sendable (simd_uchar2, simd_uchar2) -> simd_uchar2)
        добавить("simd.simd_min(simd_uchar3,simd_uchar3)", "simd_uchar3", "simd.simd_min as @Sendable (simd_uchar3, simd_uchar3) -> simd_uchar3", simd.simd_min as @Sendable (simd_uchar3, simd_uchar3) -> simd_uchar3)
        добавить("simd.simd_min(simd_uchar32,simd_uchar32)", "simd_uchar32", "simd.simd_min as @Sendable (simd_uchar32, simd_uchar32) -> simd_uchar32", simd.simd_min as @Sendable (simd_uchar32, simd_uchar32) -> simd_uchar32)
        добавить("simd.simd_min(simd_uchar4,simd_uchar4)", "simd_uchar4", "simd.simd_min as @Sendable (simd_uchar4, simd_uchar4) -> simd_uchar4", simd.simd_min as @Sendable (simd_uchar4, simd_uchar4) -> simd_uchar4)
        добавить("simd.simd_min(simd_uchar64,simd_uchar64)", "simd_uchar64", "simd.simd_min as @Sendable (simd_uchar64, simd_uchar64) -> simd_uchar64", simd.simd_min as @Sendable (simd_uchar64, simd_uchar64) -> simd_uchar64)
        добавить("simd.simd_min(simd_uchar8,simd_uchar8)", "simd_uchar8", "simd.simd_min as @Sendable (simd_uchar8, simd_uchar8) -> simd_uchar8", simd.simd_min as @Sendable (simd_uchar8, simd_uchar8) -> simd_uchar8)
        добавить("simd.simd_min(simd_uint16,simd_uint16)", "simd_uint16", "simd.simd_min as @Sendable (simd_uint16, simd_uint16) -> simd_uint16", simd.simd_min as @Sendable (simd_uint16, simd_uint16) -> simd_uint16)
        добавить("simd.simd_min(simd_uint2,simd_uint2)", "simd_uint2", "simd.simd_min as @Sendable (simd_uint2, simd_uint2) -> simd_uint2", simd.simd_min as @Sendable (simd_uint2, simd_uint2) -> simd_uint2)
        добавить("simd.simd_min(simd_uint3,simd_uint3)", "simd_uint3", "simd.simd_min as @Sendable (simd_uint3, simd_uint3) -> simd_uint3", simd.simd_min as @Sendable (simd_uint3, simd_uint3) -> simd_uint3)
        добавить("simd.simd_min(simd_uint4,simd_uint4)", "simd_uint4", "simd.simd_min as @Sendable (simd_uint4, simd_uint4) -> simd_uint4", simd.simd_min as @Sendable (simd_uint4, simd_uint4) -> simd_uint4)
        добавить("simd.simd_min(simd_uint8,simd_uint8)", "simd_uint8", "simd.simd_min as @Sendable (simd_uint8, simd_uint8) -> simd_uint8", simd.simd_min as @Sendable (simd_uint8, simd_uint8) -> simd_uint8)
        добавить("simd.simd_min(simd_ulong2,simd_ulong2)", "simd_ulong2", "simd.simd_min as @Sendable (simd_ulong2, simd_ulong2) -> simd_ulong2", simd.simd_min as @Sendable (simd_ulong2, simd_ulong2) -> simd_ulong2)
        добавить("simd.simd_min(simd_ulong3,simd_ulong3)", "simd_ulong3", "simd.simd_min as @Sendable (simd_ulong3, simd_ulong3) -> simd_ulong3", simd.simd_min as @Sendable (simd_ulong3, simd_ulong3) -> simd_ulong3)
        добавить("simd.simd_min(simd_ulong4,simd_ulong4)", "simd_ulong4", "simd.simd_min as @Sendable (simd_ulong4, simd_ulong4) -> simd_ulong4", simd.simd_min as @Sendable (simd_ulong4, simd_ulong4) -> simd_ulong4)
        добавить("simd.simd_min(simd_ulong8,simd_ulong8)", "simd_ulong8", "simd.simd_min as @Sendable (simd_ulong8, simd_ulong8) -> simd_ulong8", simd.simd_min as @Sendable (simd_ulong8, simd_ulong8) -> simd_ulong8)
        добавить("simd.simd_min(simd_ushort16,simd_ushort16)", "simd_ushort16", "simd.simd_min as @Sendable (simd_ushort16, simd_ushort16) -> simd_ushort16", simd.simd_min as @Sendable (simd_ushort16, simd_ushort16) -> simd_ushort16)
        добавить("simd.simd_min(simd_ushort2,simd_ushort2)", "simd_ushort2", "simd.simd_min as @Sendable (simd_ushort2, simd_ushort2) -> simd_ushort2", simd.simd_min as @Sendable (simd_ushort2, simd_ushort2) -> simd_ushort2)
        добавить("simd.simd_min(simd_ushort3,simd_ushort3)", "simd_ushort3", "simd.simd_min as @Sendable (simd_ushort3, simd_ushort3) -> simd_ushort3", simd.simd_min as @Sendable (simd_ushort3, simd_ushort3) -> simd_ushort3)
        добавить("simd.simd_min(simd_ushort32,simd_ushort32)", "simd_ushort32", "simd.simd_min as @Sendable (simd_ushort32, simd_ushort32) -> simd_ushort32", simd.simd_min as @Sendable (simd_ushort32, simd_ushort32) -> simd_ushort32)
        добавить("simd.simd_min(simd_ushort4,simd_ushort4)", "simd_ushort4", "simd.simd_min as @Sendable (simd_ushort4, simd_ushort4) -> simd_ushort4", simd.simd_min as @Sendable (simd_ushort4, simd_ushort4) -> simd_ushort4)
        добавить("simd.simd_min(simd_ushort8,simd_ushort8)", "simd_ushort8", "simd.simd_min as @Sendable (simd_ushort8, simd_ushort8) -> simd_ushort8", simd.simd_min as @Sendable (simd_ushort8, simd_ushort8) -> simd_ushort8)
        добавить("simd.simd_mix(Double,Double,Double)", "Double", "simd.simd_mix as @Sendable (Double, Double, Double) -> Double", simd.simd_mix as @Sendable (Double, Double, Double) -> Double)
        добавить("simd.simd_mix(Float,Float,Float)", "Float", "simd.simd_mix as @Sendable (Float, Float, Float) -> Float", simd.simd_mix as @Sendable (Float, Float, Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_mix(Float16,Float16,Float16)", "Float16", "simd.simd_mix as @Sendable (Float16, Float16, Float16) -> Float16", simd.simd_mix as @Sendable (Float16, Float16, Float16) -> Float16)
        #endif
        добавить("simd.simd_mix(simd_double2,simd_double2,simd_double2)", "simd_double2", "simd.simd_mix as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2", simd.simd_mix as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2)
        добавить("simd.simd_mix(simd_double3,simd_double3,simd_double3)", "simd_double3", "simd.simd_mix as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3", simd.simd_mix as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3)
        добавить("simd.simd_mix(simd_double4,simd_double4,simd_double4)", "simd_double4", "simd.simd_mix as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4", simd.simd_mix as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4)
        добавить("simd.simd_mix(simd_double8,simd_double8,simd_double8)", "simd_double8", "simd.simd_mix as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8", simd.simd_mix as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8)
    }

    private mutating func часть2688() {
        добавить("simd.simd_mix(simd_float16,simd_float16,simd_float16)", "simd_float16", "simd.simd_mix as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16", simd.simd_mix as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16)
        добавить("simd.simd_mix(simd_float2,simd_float2,simd_float2)", "simd_float2", "simd.simd_mix as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2", simd.simd_mix as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2)
        добавить("simd.simd_mix(simd_float3,simd_float3,simd_float3)", "simd_float3", "simd.simd_mix as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3", simd.simd_mix as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3)
        добавить("simd.simd_mix(simd_float4,simd_float4,simd_float4)", "simd_float4", "simd.simd_mix as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4", simd.simd_mix as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4)
        добавить("simd.simd_mix(simd_float8,simd_float8,simd_float8)", "simd_float8", "simd.simd_mix as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8", simd.simd_mix as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_mix(simd_half16,simd_half16,simd_half16)", "simd_half16", "simd.simd_mix as @Sendable (simd_half16, simd_half16, simd_half16) -> simd_half16", simd.simd_mix as @Sendable (simd_half16, simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_mix(simd_half2,simd_half2,simd_half2)", "simd_half2", "simd.simd_mix as @Sendable (simd_half2, simd_half2, simd_half2) -> simd_half2", simd.simd_mix as @Sendable (simd_half2, simd_half2, simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_mix(simd_half3,simd_half3,simd_half3)", "simd_half3", "simd.simd_mix as @Sendable (simd_half3, simd_half3, simd_half3) -> simd_half3", simd.simd_mix as @Sendable (simd_half3, simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_mix(simd_half32,simd_half32,simd_half32)", "simd_half32", "simd.simd_mix as @Sendable (simd_half32, simd_half32, simd_half32) -> simd_half32", simd.simd_mix as @Sendable (simd_half32, simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_mix(simd_half4,simd_half4,simd_half4)", "simd_half4", "simd.simd_mix as @Sendable (simd_half4, simd_half4, simd_half4) -> simd_half4", simd.simd_mix as @Sendable (simd_half4, simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_mix(simd_half8,simd_half8,simd_half8)", "simd_half8", "simd.simd_mix as @Sendable (simd_half8, simd_half8, simd_half8) -> simd_half8", simd.simd_mix as @Sendable (simd_half8, simd_half8, simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_muladd(Double,Double,Double)", "Double", "simd.simd_muladd as @Sendable (Double, Double, Double) -> Double", simd.simd_muladd as @Sendable (Double, Double, Double) -> Double)
        добавить("simd.simd_muladd(Float,Float,Float)", "Float", "simd.simd_muladd as @Sendable (Float, Float, Float) -> Float", simd.simd_muladd as @Sendable (Float, Float, Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_muladd(Float16,Float16,Float16)", "Float16", "simd.simd_muladd as @Sendable (Float16, Float16, Float16) -> Float16", simd.simd_muladd as @Sendable (Float16, Float16, Float16) -> Float16)
        #endif
        добавить("simd.simd_muladd(simd_double2,simd_double2,simd_double2)", "simd_double2", "simd.simd_muladd as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2", simd.simd_muladd as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2)
        добавить("simd.simd_muladd(simd_double3,simd_double3,simd_double3)", "simd_double3", "simd.simd_muladd as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3", simd.simd_muladd as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3)
        добавить("simd.simd_muladd(simd_double4,simd_double4,simd_double4)", "simd_double4", "simd.simd_muladd as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4", simd.simd_muladd as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4)
        добавить("simd.simd_muladd(simd_double8,simd_double8,simd_double8)", "simd_double8", "simd.simd_muladd as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8", simd.simd_muladd as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8)
        добавить("simd.simd_muladd(simd_float16,simd_float16,simd_float16)", "simd_float16", "simd.simd_muladd as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16", simd.simd_muladd as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16)
        добавить("simd.simd_muladd(simd_float2,simd_float2,simd_float2)", "simd_float2", "simd.simd_muladd as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2", simd.simd_muladd as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2)
        добавить("simd.simd_muladd(simd_float3,simd_float3,simd_float3)", "simd_float3", "simd.simd_muladd as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3", simd.simd_muladd as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3)
        добавить("simd.simd_muladd(simd_float4,simd_float4,simd_float4)", "simd_float4", "simd.simd_muladd as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4", simd.simd_muladd as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4)
        добавить("simd.simd_muladd(simd_float8,simd_float8,simd_float8)", "simd_float8", "simd.simd_muladd as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8", simd.simd_muladd as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_muladd(simd_half16,simd_half16,simd_half16)", "simd_half16", "simd.simd_muladd as @Sendable (simd_half16, simd_half16, simd_half16) -> simd_half16", simd.simd_muladd as @Sendable (simd_half16, simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_muladd(simd_half2,simd_half2,simd_half2)", "simd_half2", "simd.simd_muladd as @Sendable (simd_half2, simd_half2, simd_half2) -> simd_half2", simd.simd_muladd as @Sendable (simd_half2, simd_half2, simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_muladd(simd_half3,simd_half3,simd_half3)", "simd_half3", "simd.simd_muladd as @Sendable (simd_half3, simd_half3, simd_half3) -> simd_half3", simd.simd_muladd as @Sendable (simd_half3, simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_muladd(simd_half32,simd_half32,simd_half32)", "simd_half32", "simd.simd_muladd as @Sendable (simd_half32, simd_half32, simd_half32) -> simd_half32", simd.simd_muladd as @Sendable (simd_half32, simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_muladd(simd_half4,simd_half4,simd_half4)", "simd_half4", "simd.simd_muladd as @Sendable (simd_half4, simd_half4, simd_half4) -> simd_half4", simd.simd_muladd as @Sendable (simd_half4, simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_muladd(simd_half8,simd_half8,simd_half8)", "simd_half8", "simd.simd_muladd as @Sendable (simd_half8, simd_half8, simd_half8) -> simd_half8", simd.simd_muladd as @Sendable (simd_half8, simd_half8, simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_precise_recip(Double)", "Double", "simd.simd_precise_recip as @Sendable (Double) -> Double", simd.simd_precise_recip as @Sendable (Double) -> Double)
        добавить("simd.simd_precise_recip(Float)", "Float", "simd.simd_precise_recip as @Sendable (Float) -> Float", simd.simd_precise_recip as @Sendable (Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_precise_recip(Float16)", "Float16", "simd.simd_precise_recip as @Sendable (Float16) -> Float16", simd.simd_precise_recip as @Sendable (Float16) -> Float16)
        #endif
        добавить("simd.simd_precise_recip(simd_double2)", "simd_double2", "simd.simd_precise_recip as @Sendable (simd_double2) -> simd_double2", simd.simd_precise_recip as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_precise_recip(simd_double3)", "simd_double3", "simd.simd_precise_recip as @Sendable (simd_double3) -> simd_double3", simd.simd_precise_recip as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_precise_recip(simd_double4)", "simd_double4", "simd.simd_precise_recip as @Sendable (simd_double4) -> simd_double4", simd.simd_precise_recip as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_precise_recip(simd_double8)", "simd_double8", "simd.simd_precise_recip as @Sendable (simd_double8) -> simd_double8", simd.simd_precise_recip as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_precise_recip(simd_float16)", "simd_float16", "simd.simd_precise_recip as @Sendable (simd_float16) -> simd_float16", simd.simd_precise_recip as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_precise_recip(simd_float2)", "simd_float2", "simd.simd_precise_recip as @Sendable (simd_float2) -> simd_float2", simd.simd_precise_recip as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_precise_recip(simd_float3)", "simd_float3", "simd.simd_precise_recip as @Sendable (simd_float3) -> simd_float3", simd.simd_precise_recip as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_precise_recip(simd_float4)", "simd_float4", "simd.simd_precise_recip as @Sendable (simd_float4) -> simd_float4", simd.simd_precise_recip as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_precise_recip(simd_float8)", "simd_float8", "simd.simd_precise_recip as @Sendable (simd_float8) -> simd_float8", simd.simd_precise_recip as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_precise_recip(simd_half16)", "simd_half16", "simd.simd_precise_recip as @Sendable (simd_half16) -> simd_half16", simd.simd_precise_recip as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_recip(simd_half2)", "simd_half2", "simd.simd_precise_recip as @Sendable (simd_half2) -> simd_half2", simd.simd_precise_recip as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_recip(simd_half3)", "simd_half3", "simd.simd_precise_recip as @Sendable (simd_half3) -> simd_half3", simd.simd_precise_recip as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_recip(simd_half32)", "simd_half32", "simd.simd_precise_recip as @Sendable (simd_half32) -> simd_half32", simd.simd_precise_recip as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_recip(simd_half4)", "simd_half4", "simd.simd_precise_recip as @Sendable (simd_half4) -> simd_half4", simd.simd_precise_recip as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_recip(simd_half8)", "simd_half8", "simd.simd_precise_recip as @Sendable (simd_half8) -> simd_half8", simd.simd_precise_recip as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_precise_rsqrt(Double)", "Double", "simd.simd_precise_rsqrt as @Sendable (Double) -> Double", simd.simd_precise_rsqrt as @Sendable (Double) -> Double)
    }

    private mutating func часть2736() {
        добавить("simd.simd_precise_rsqrt(Float)", "Float", "simd.simd_precise_rsqrt as @Sendable (Float) -> Float", simd.simd_precise_rsqrt as @Sendable (Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_precise_rsqrt(Float16)", "Float16", "simd.simd_precise_rsqrt as @Sendable (Float16) -> Float16", simd.simd_precise_rsqrt as @Sendable (Float16) -> Float16)
        #endif
        добавить("simd.simd_precise_rsqrt(simd_double2)", "simd_double2", "simd.simd_precise_rsqrt as @Sendable (simd_double2) -> simd_double2", simd.simd_precise_rsqrt as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_precise_rsqrt(simd_double3)", "simd_double3", "simd.simd_precise_rsqrt as @Sendable (simd_double3) -> simd_double3", simd.simd_precise_rsqrt as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_precise_rsqrt(simd_double4)", "simd_double4", "simd.simd_precise_rsqrt as @Sendable (simd_double4) -> simd_double4", simd.simd_precise_rsqrt as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_precise_rsqrt(simd_double8)", "simd_double8", "simd.simd_precise_rsqrt as @Sendable (simd_double8) -> simd_double8", simd.simd_precise_rsqrt as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_precise_rsqrt(simd_float16)", "simd_float16", "simd.simd_precise_rsqrt as @Sendable (simd_float16) -> simd_float16", simd.simd_precise_rsqrt as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_precise_rsqrt(simd_float2)", "simd_float2", "simd.simd_precise_rsqrt as @Sendable (simd_float2) -> simd_float2", simd.simd_precise_rsqrt as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_precise_rsqrt(simd_float3)", "simd_float3", "simd.simd_precise_rsqrt as @Sendable (simd_float3) -> simd_float3", simd.simd_precise_rsqrt as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_precise_rsqrt(simd_float4)", "simd_float4", "simd.simd_precise_rsqrt as @Sendable (simd_float4) -> simd_float4", simd.simd_precise_rsqrt as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_precise_rsqrt(simd_float8)", "simd_float8", "simd.simd_precise_rsqrt as @Sendable (simd_float8) -> simd_float8", simd.simd_precise_rsqrt as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_precise_rsqrt(simd_half16)", "simd_half16", "simd.simd_precise_rsqrt as @Sendable (simd_half16) -> simd_half16", simd.simd_precise_rsqrt as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_rsqrt(simd_half2)", "simd_half2", "simd.simd_precise_rsqrt as @Sendable (simd_half2) -> simd_half2", simd.simd_precise_rsqrt as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_rsqrt(simd_half3)", "simd_half3", "simd.simd_precise_rsqrt as @Sendable (simd_half3) -> simd_half3", simd.simd_precise_rsqrt as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_rsqrt(simd_half32)", "simd_half32", "simd.simd_precise_rsqrt as @Sendable (simd_half32) -> simd_half32", simd.simd_precise_rsqrt as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_rsqrt(simd_half4)", "simd_half4", "simd.simd_precise_rsqrt as @Sendable (simd_half4) -> simd_half4", simd.simd_precise_rsqrt as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_precise_rsqrt(simd_half8)", "simd_half8", "simd.simd_precise_rsqrt as @Sendable (simd_half8) -> simd_half8", simd.simd_precise_rsqrt as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_recip(Double)", "Double", "simd.simd_recip as @Sendable (Double) -> Double", simd.simd_recip as @Sendable (Double) -> Double)
        добавить("simd.simd_recip(Float)", "Float", "simd.simd_recip as @Sendable (Float) -> Float", simd.simd_recip as @Sendable (Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_recip(Float16)", "Float16", "simd.simd_recip as @Sendable (Float16) -> Float16", simd.simd_recip as @Sendable (Float16) -> Float16)
        #endif
        добавить("simd.simd_recip(simd_double2)", "simd_double2", "simd.simd_recip as @Sendable (simd_double2) -> simd_double2", simd.simd_recip as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_recip(simd_double3)", "simd_double3", "simd.simd_recip as @Sendable (simd_double3) -> simd_double3", simd.simd_recip as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_recip(simd_double4)", "simd_double4", "simd.simd_recip as @Sendable (simd_double4) -> simd_double4", simd.simd_recip as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_recip(simd_double8)", "simd_double8", "simd.simd_recip as @Sendable (simd_double8) -> simd_double8", simd.simd_recip as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_recip(simd_float16)", "simd_float16", "simd.simd_recip as @Sendable (simd_float16) -> simd_float16", simd.simd_recip as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_recip(simd_float2)", "simd_float2", "simd.simd_recip as @Sendable (simd_float2) -> simd_float2", simd.simd_recip as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_recip(simd_float3)", "simd_float3", "simd.simd_recip as @Sendable (simd_float3) -> simd_float3", simd.simd_recip as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_recip(simd_float4)", "simd_float4", "simd.simd_recip as @Sendable (simd_float4) -> simd_float4", simd.simd_recip as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_recip(simd_float8)", "simd_float8", "simd.simd_recip as @Sendable (simd_float8) -> simd_float8", simd.simd_recip as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_recip(simd_half16)", "simd_half16", "simd.simd_recip as @Sendable (simd_half16) -> simd_half16", simd.simd_recip as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_recip(simd_half2)", "simd_half2", "simd.simd_recip as @Sendable (simd_half2) -> simd_half2", simd.simd_recip as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_recip(simd_half3)", "simd_half3", "simd.simd_recip as @Sendable (simd_half3) -> simd_half3", simd.simd_recip as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_recip(simd_half32)", "simd_half32", "simd.simd_recip as @Sendable (simd_half32) -> simd_half32", simd.simd_recip as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_recip(simd_half4)", "simd_half4", "simd.simd_recip as @Sendable (simd_half4) -> simd_half4", simd.simd_recip as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_recip(simd_half8)", "simd_half8", "simd.simd_recip as @Sendable (simd_half8) -> simd_half8", simd.simd_recip as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_reduce_add(simd_char16)", "CChar", "simd.simd_reduce_add as @Sendable (simd_char16) -> CChar", simd.simd_reduce_add as @Sendable (simd_char16) -> CChar)
        добавить("simd.simd_reduce_add(simd_char2)", "CChar", "simd.simd_reduce_add as @Sendable (simd_char2) -> CChar", simd.simd_reduce_add as @Sendable (simd_char2) -> CChar)
        добавить("simd.simd_reduce_add(simd_char3)", "CChar", "simd.simd_reduce_add as @Sendable (simd_char3) -> CChar", simd.simd_reduce_add as @Sendable (simd_char3) -> CChar)
        добавить("simd.simd_reduce_add(simd_char32)", "CChar", "simd.simd_reduce_add as @Sendable (simd_char32) -> CChar", simd.simd_reduce_add as @Sendable (simd_char32) -> CChar)
        добавить("simd.simd_reduce_add(simd_char4)", "CChar", "simd.simd_reduce_add as @Sendable (simd_char4) -> CChar", simd.simd_reduce_add as @Sendable (simd_char4) -> CChar)
        добавить("simd.simd_reduce_add(simd_char64)", "CChar", "simd.simd_reduce_add as @Sendable (simd_char64) -> CChar", simd.simd_reduce_add as @Sendable (simd_char64) -> CChar)
        добавить("simd.simd_reduce_add(simd_char8)", "CChar", "simd.simd_reduce_add as @Sendable (simd_char8) -> CChar", simd.simd_reduce_add as @Sendable (simd_char8) -> CChar)
        добавить("simd.simd_reduce_add(simd_double2)", "Double", "simd.simd_reduce_add as @Sendable (simd_double2) -> Double", simd.simd_reduce_add as @Sendable (simd_double2) -> Double)
        добавить("simd.simd_reduce_add(simd_double3)", "Double", "simd.simd_reduce_add as @Sendable (simd_double3) -> Double", simd.simd_reduce_add as @Sendable (simd_double3) -> Double)
        добавить("simd.simd_reduce_add(simd_double4)", "Double", "simd.simd_reduce_add as @Sendable (simd_double4) -> Double", simd.simd_reduce_add as @Sendable (simd_double4) -> Double)
        добавить("simd.simd_reduce_add(simd_double8)", "Double", "simd.simd_reduce_add as @Sendable (simd_double8) -> Double", simd.simd_reduce_add as @Sendable (simd_double8) -> Double)
        добавить("simd.simd_reduce_add(simd_float16)", "Float", "simd.simd_reduce_add as @Sendable (simd_float16) -> Float", simd.simd_reduce_add as @Sendable (simd_float16) -> Float)
        добавить("simd.simd_reduce_add(simd_float2)", "Float", "simd.simd_reduce_add as @Sendable (simd_float2) -> Float", simd.simd_reduce_add as @Sendable (simd_float2) -> Float)
    }

    private mutating func часть2784() {
        добавить("simd.simd_reduce_add(simd_float3)", "Float", "simd.simd_reduce_add as @Sendable (simd_float3) -> Float", simd.simd_reduce_add as @Sendable (simd_float3) -> Float)
        добавить("simd.simd_reduce_add(simd_float4)", "Float", "simd.simd_reduce_add as @Sendable (simd_float4) -> Float", simd.simd_reduce_add as @Sendable (simd_float4) -> Float)
        добавить("simd.simd_reduce_add(simd_float8)", "Float", "simd.simd_reduce_add as @Sendable (simd_float8) -> Float", simd.simd_reduce_add as @Sendable (simd_float8) -> Float)
        #if arch(arm64)
        добавить("simd.simd_reduce_add(simd_half16)", "Float16", "simd.simd_reduce_add as @Sendable (simd_half16) -> Float16", simd.simd_reduce_add as @Sendable (simd_half16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_add(simd_half2)", "Float16", "simd.simd_reduce_add as @Sendable (simd_half2) -> Float16", simd.simd_reduce_add as @Sendable (simd_half2) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_add(simd_half3)", "Float16", "simd.simd_reduce_add as @Sendable (simd_half3) -> Float16", simd.simd_reduce_add as @Sendable (simd_half3) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_add(simd_half32)", "Float16", "simd.simd_reduce_add as @Sendable (simd_half32) -> Float16", simd.simd_reduce_add as @Sendable (simd_half32) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_add(simd_half4)", "Float16", "simd.simd_reduce_add as @Sendable (simd_half4) -> Float16", simd.simd_reduce_add as @Sendable (simd_half4) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_add(simd_half8)", "Float16", "simd.simd_reduce_add as @Sendable (simd_half8) -> Float16", simd.simd_reduce_add as @Sendable (simd_half8) -> Float16)
        #endif
        добавить("simd.simd_reduce_add(simd_int16)", "Int32", "simd.simd_reduce_add as @Sendable (simd_int16) -> Int32", simd.simd_reduce_add as @Sendable (simd_int16) -> Int32)
        добавить("simd.simd_reduce_add(simd_int2)", "Int32", "simd.simd_reduce_add as @Sendable (simd_int2) -> Int32", simd.simd_reduce_add as @Sendable (simd_int2) -> Int32)
        добавить("simd.simd_reduce_add(simd_int3)", "Int32", "simd.simd_reduce_add as @Sendable (simd_int3) -> Int32", simd.simd_reduce_add as @Sendable (simd_int3) -> Int32)
        добавить("simd.simd_reduce_add(simd_int4)", "Int32", "simd.simd_reduce_add as @Sendable (simd_int4) -> Int32", simd.simd_reduce_add as @Sendable (simd_int4) -> Int32)
        добавить("simd.simd_reduce_add(simd_int8)", "Int32", "simd.simd_reduce_add as @Sendable (simd_int8) -> Int32", simd.simd_reduce_add as @Sendable (simd_int8) -> Int32)
        добавить("simd.simd_reduce_add(simd_long2)", "simd_long1", "simd.simd_reduce_add as @Sendable (simd_long2) -> simd_long1", simd.simd_reduce_add as @Sendable (simd_long2) -> simd_long1)
        добавить("simd.simd_reduce_add(simd_long3)", "simd_long1", "simd.simd_reduce_add as @Sendable (simd_long3) -> simd_long1", simd.simd_reduce_add as @Sendable (simd_long3) -> simd_long1)
        добавить("simd.simd_reduce_add(simd_long4)", "simd_long1", "simd.simd_reduce_add as @Sendable (simd_long4) -> simd_long1", simd.simd_reduce_add as @Sendable (simd_long4) -> simd_long1)
        добавить("simd.simd_reduce_add(simd_long8)", "simd_long1", "simd.simd_reduce_add as @Sendable (simd_long8) -> simd_long1", simd.simd_reduce_add as @Sendable (simd_long8) -> simd_long1)
        добавить("simd.simd_reduce_add(simd_short16)", "Int16", "simd.simd_reduce_add as @Sendable (simd_short16) -> Int16", simd.simd_reduce_add as @Sendable (simd_short16) -> Int16)
        добавить("simd.simd_reduce_add(simd_short2)", "Int16", "simd.simd_reduce_add as @Sendable (simd_short2) -> Int16", simd.simd_reduce_add as @Sendable (simd_short2) -> Int16)
        добавить("simd.simd_reduce_add(simd_short3)", "Int16", "simd.simd_reduce_add as @Sendable (simd_short3) -> Int16", simd.simd_reduce_add as @Sendable (simd_short3) -> Int16)
        добавить("simd.simd_reduce_add(simd_short32)", "Int16", "simd.simd_reduce_add as @Sendable (simd_short32) -> Int16", simd.simd_reduce_add as @Sendable (simd_short32) -> Int16)
        добавить("simd.simd_reduce_add(simd_short4)", "Int16", "simd.simd_reduce_add as @Sendable (simd_short4) -> Int16", simd.simd_reduce_add as @Sendable (simd_short4) -> Int16)
        добавить("simd.simd_reduce_add(simd_short8)", "Int16", "simd.simd_reduce_add as @Sendable (simd_short8) -> Int16", simd.simd_reduce_add as @Sendable (simd_short8) -> Int16)
        добавить("simd.simd_reduce_add(simd_uchar16)", "UInt8", "simd.simd_reduce_add as @Sendable (simd_uchar16) -> UInt8", simd.simd_reduce_add as @Sendable (simd_uchar16) -> UInt8)
        добавить("simd.simd_reduce_add(simd_uchar2)", "UInt8", "simd.simd_reduce_add as @Sendable (simd_uchar2) -> UInt8", simd.simd_reduce_add as @Sendable (simd_uchar2) -> UInt8)
        добавить("simd.simd_reduce_add(simd_uchar3)", "UInt8", "simd.simd_reduce_add as @Sendable (simd_uchar3) -> UInt8", simd.simd_reduce_add as @Sendable (simd_uchar3) -> UInt8)
        добавить("simd.simd_reduce_add(simd_uchar32)", "UInt8", "simd.simd_reduce_add as @Sendable (simd_uchar32) -> UInt8", simd.simd_reduce_add as @Sendable (simd_uchar32) -> UInt8)
        добавить("simd.simd_reduce_add(simd_uchar4)", "UInt8", "simd.simd_reduce_add as @Sendable (simd_uchar4) -> UInt8", simd.simd_reduce_add as @Sendable (simd_uchar4) -> UInt8)
        добавить("simd.simd_reduce_add(simd_uchar64)", "UInt8", "simd.simd_reduce_add as @Sendable (simd_uchar64) -> UInt8", simd.simd_reduce_add as @Sendable (simd_uchar64) -> UInt8)
        добавить("simd.simd_reduce_add(simd_uchar8)", "UInt8", "simd.simd_reduce_add as @Sendable (simd_uchar8) -> UInt8", simd.simd_reduce_add as @Sendable (simd_uchar8) -> UInt8)
        добавить("simd.simd_reduce_add(simd_uint16)", "UInt32", "simd.simd_reduce_add as @Sendable (simd_uint16) -> UInt32", simd.simd_reduce_add as @Sendable (simd_uint16) -> UInt32)
        добавить("simd.simd_reduce_add(simd_uint2)", "UInt32", "simd.simd_reduce_add as @Sendable (simd_uint2) -> UInt32", simd.simd_reduce_add as @Sendable (simd_uint2) -> UInt32)
        добавить("simd.simd_reduce_add(simd_uint3)", "UInt32", "simd.simd_reduce_add as @Sendable (simd_uint3) -> UInt32", simd.simd_reduce_add as @Sendable (simd_uint3) -> UInt32)
        добавить("simd.simd_reduce_add(simd_uint4)", "UInt32", "simd.simd_reduce_add as @Sendable (simd_uint4) -> UInt32", simd.simd_reduce_add as @Sendable (simd_uint4) -> UInt32)
        добавить("simd.simd_reduce_add(simd_uint8)", "UInt32", "simd.simd_reduce_add as @Sendable (simd_uint8) -> UInt32", simd.simd_reduce_add as @Sendable (simd_uint8) -> UInt32)
        добавить("simd.simd_reduce_add(simd_ulong2)", "simd_ulong1", "simd.simd_reduce_add as @Sendable (simd_ulong2) -> simd_ulong1", simd.simd_reduce_add as @Sendable (simd_ulong2) -> simd_ulong1)
        добавить("simd.simd_reduce_add(simd_ulong3)", "simd_ulong1", "simd.simd_reduce_add as @Sendable (simd_ulong3) -> simd_ulong1", simd.simd_reduce_add as @Sendable (simd_ulong3) -> simd_ulong1)
        добавить("simd.simd_reduce_add(simd_ulong4)", "simd_ulong1", "simd.simd_reduce_add as @Sendable (simd_ulong4) -> simd_ulong1", simd.simd_reduce_add as @Sendable (simd_ulong4) -> simd_ulong1)
        добавить("simd.simd_reduce_add(simd_ulong8)", "simd_ulong1", "simd.simd_reduce_add as @Sendable (simd_ulong8) -> simd_ulong1", simd.simd_reduce_add as @Sendable (simd_ulong8) -> simd_ulong1)
        добавить("simd.simd_reduce_add(simd_ushort16)", "UInt16", "simd.simd_reduce_add as @Sendable (simd_ushort16) -> UInt16", simd.simd_reduce_add as @Sendable (simd_ushort16) -> UInt16)
        добавить("simd.simd_reduce_add(simd_ushort2)", "UInt16", "simd.simd_reduce_add as @Sendable (simd_ushort2) -> UInt16", simd.simd_reduce_add as @Sendable (simd_ushort2) -> UInt16)
        добавить("simd.simd_reduce_add(simd_ushort3)", "UInt16", "simd.simd_reduce_add as @Sendable (simd_ushort3) -> UInt16", simd.simd_reduce_add as @Sendable (simd_ushort3) -> UInt16)
        добавить("simd.simd_reduce_add(simd_ushort32)", "UInt16", "simd.simd_reduce_add as @Sendable (simd_ushort32) -> UInt16", simd.simd_reduce_add as @Sendable (simd_ushort32) -> UInt16)
        добавить("simd.simd_reduce_add(simd_ushort4)", "UInt16", "simd.simd_reduce_add as @Sendable (simd_ushort4) -> UInt16", simd.simd_reduce_add as @Sendable (simd_ushort4) -> UInt16)
        добавить("simd.simd_reduce_add(simd_ushort8)", "UInt16", "simd.simd_reduce_add as @Sendable (simd_ushort8) -> UInt16", simd.simd_reduce_add as @Sendable (simd_ushort8) -> UInt16)
        добавить("simd.simd_reduce_max(simd_char16)", "CChar", "simd.simd_reduce_max as @Sendable (simd_char16) -> CChar", simd.simd_reduce_max as @Sendable (simd_char16) -> CChar)
        добавить("simd.simd_reduce_max(simd_char2)", "CChar", "simd.simd_reduce_max as @Sendable (simd_char2) -> CChar", simd.simd_reduce_max as @Sendable (simd_char2) -> CChar)
    }

    private mutating func часть2832() {
        добавить("simd.simd_reduce_max(simd_char3)", "CChar", "simd.simd_reduce_max as @Sendable (simd_char3) -> CChar", simd.simd_reduce_max as @Sendable (simd_char3) -> CChar)
        добавить("simd.simd_reduce_max(simd_char32)", "CChar", "simd.simd_reduce_max as @Sendable (simd_char32) -> CChar", simd.simd_reduce_max as @Sendable (simd_char32) -> CChar)
        добавить("simd.simd_reduce_max(simd_char4)", "CChar", "simd.simd_reduce_max as @Sendable (simd_char4) -> CChar", simd.simd_reduce_max as @Sendable (simd_char4) -> CChar)
        добавить("simd.simd_reduce_max(simd_char64)", "CChar", "simd.simd_reduce_max as @Sendable (simd_char64) -> CChar", simd.simd_reduce_max as @Sendable (simd_char64) -> CChar)
        добавить("simd.simd_reduce_max(simd_char8)", "CChar", "simd.simd_reduce_max as @Sendable (simd_char8) -> CChar", simd.simd_reduce_max as @Sendable (simd_char8) -> CChar)
        добавить("simd.simd_reduce_max(simd_double2)", "Double", "simd.simd_reduce_max as @Sendable (simd_double2) -> Double", simd.simd_reduce_max as @Sendable (simd_double2) -> Double)
        добавить("simd.simd_reduce_max(simd_double3)", "Double", "simd.simd_reduce_max as @Sendable (simd_double3) -> Double", simd.simd_reduce_max as @Sendable (simd_double3) -> Double)
        добавить("simd.simd_reduce_max(simd_double4)", "Double", "simd.simd_reduce_max as @Sendable (simd_double4) -> Double", simd.simd_reduce_max as @Sendable (simd_double4) -> Double)
        добавить("simd.simd_reduce_max(simd_double8)", "Double", "simd.simd_reduce_max as @Sendable (simd_double8) -> Double", simd.simd_reduce_max as @Sendable (simd_double8) -> Double)
        добавить("simd.simd_reduce_max(simd_float16)", "Float", "simd.simd_reduce_max as @Sendable (simd_float16) -> Float", simd.simd_reduce_max as @Sendable (simd_float16) -> Float)
        добавить("simd.simd_reduce_max(simd_float2)", "Float", "simd.simd_reduce_max as @Sendable (simd_float2) -> Float", simd.simd_reduce_max as @Sendable (simd_float2) -> Float)
        добавить("simd.simd_reduce_max(simd_float3)", "Float", "simd.simd_reduce_max as @Sendable (simd_float3) -> Float", simd.simd_reduce_max as @Sendable (simd_float3) -> Float)
        добавить("simd.simd_reduce_max(simd_float4)", "Float", "simd.simd_reduce_max as @Sendable (simd_float4) -> Float", simd.simd_reduce_max as @Sendable (simd_float4) -> Float)
        добавить("simd.simd_reduce_max(simd_float8)", "Float", "simd.simd_reduce_max as @Sendable (simd_float8) -> Float", simd.simd_reduce_max as @Sendable (simd_float8) -> Float)
        #if arch(arm64)
        добавить("simd.simd_reduce_max(simd_half16)", "Float16", "simd.simd_reduce_max as @Sendable (simd_half16) -> Float16", simd.simd_reduce_max as @Sendable (simd_half16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_max(simd_half2)", "Float16", "simd.simd_reduce_max as @Sendable (simd_half2) -> Float16", simd.simd_reduce_max as @Sendable (simd_half2) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_max(simd_half3)", "Float16", "simd.simd_reduce_max as @Sendable (simd_half3) -> Float16", simd.simd_reduce_max as @Sendable (simd_half3) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_max(simd_half32)", "Float16", "simd.simd_reduce_max as @Sendable (simd_half32) -> Float16", simd.simd_reduce_max as @Sendable (simd_half32) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_max(simd_half4)", "Float16", "simd.simd_reduce_max as @Sendable (simd_half4) -> Float16", simd.simd_reduce_max as @Sendable (simd_half4) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_max(simd_half8)", "Float16", "simd.simd_reduce_max as @Sendable (simd_half8) -> Float16", simd.simd_reduce_max as @Sendable (simd_half8) -> Float16)
        #endif
        добавить("simd.simd_reduce_max(simd_int16)", "Int32", "simd.simd_reduce_max as @Sendable (simd_int16) -> Int32", simd.simd_reduce_max as @Sendable (simd_int16) -> Int32)
        добавить("simd.simd_reduce_max(simd_int2)", "Int32", "simd.simd_reduce_max as @Sendable (simd_int2) -> Int32", simd.simd_reduce_max as @Sendable (simd_int2) -> Int32)
        добавить("simd.simd_reduce_max(simd_int3)", "Int32", "simd.simd_reduce_max as @Sendable (simd_int3) -> Int32", simd.simd_reduce_max as @Sendable (simd_int3) -> Int32)
        добавить("simd.simd_reduce_max(simd_int4)", "Int32", "simd.simd_reduce_max as @Sendable (simd_int4) -> Int32", simd.simd_reduce_max as @Sendable (simd_int4) -> Int32)
        добавить("simd.simd_reduce_max(simd_int8)", "Int32", "simd.simd_reduce_max as @Sendable (simd_int8) -> Int32", simd.simd_reduce_max as @Sendable (simd_int8) -> Int32)
        добавить("simd.simd_reduce_max(simd_long2)", "simd_long1", "simd.simd_reduce_max as @Sendable (simd_long2) -> simd_long1", simd.simd_reduce_max as @Sendable (simd_long2) -> simd_long1)
        добавить("simd.simd_reduce_max(simd_long3)", "simd_long1", "simd.simd_reduce_max as @Sendable (simd_long3) -> simd_long1", simd.simd_reduce_max as @Sendable (simd_long3) -> simd_long1)
        добавить("simd.simd_reduce_max(simd_long4)", "simd_long1", "simd.simd_reduce_max as @Sendable (simd_long4) -> simd_long1", simd.simd_reduce_max as @Sendable (simd_long4) -> simd_long1)
        добавить("simd.simd_reduce_max(simd_long8)", "simd_long1", "simd.simd_reduce_max as @Sendable (simd_long8) -> simd_long1", simd.simd_reduce_max as @Sendable (simd_long8) -> simd_long1)
        добавить("simd.simd_reduce_max(simd_short16)", "Int16", "simd.simd_reduce_max as @Sendable (simd_short16) -> Int16", simd.simd_reduce_max as @Sendable (simd_short16) -> Int16)
        добавить("simd.simd_reduce_max(simd_short2)", "Int16", "simd.simd_reduce_max as @Sendable (simd_short2) -> Int16", simd.simd_reduce_max as @Sendable (simd_short2) -> Int16)
        добавить("simd.simd_reduce_max(simd_short3)", "Int16", "simd.simd_reduce_max as @Sendable (simd_short3) -> Int16", simd.simd_reduce_max as @Sendable (simd_short3) -> Int16)
        добавить("simd.simd_reduce_max(simd_short32)", "Int16", "simd.simd_reduce_max as @Sendable (simd_short32) -> Int16", simd.simd_reduce_max as @Sendable (simd_short32) -> Int16)
        добавить("simd.simd_reduce_max(simd_short4)", "Int16", "simd.simd_reduce_max as @Sendable (simd_short4) -> Int16", simd.simd_reduce_max as @Sendable (simd_short4) -> Int16)
        добавить("simd.simd_reduce_max(simd_short8)", "Int16", "simd.simd_reduce_max as @Sendable (simd_short8) -> Int16", simd.simd_reduce_max as @Sendable (simd_short8) -> Int16)
        добавить("simd.simd_reduce_max(simd_uchar16)", "UInt8", "simd.simd_reduce_max as @Sendable (simd_uchar16) -> UInt8", simd.simd_reduce_max as @Sendable (simd_uchar16) -> UInt8)
        добавить("simd.simd_reduce_max(simd_uchar2)", "UInt8", "simd.simd_reduce_max as @Sendable (simd_uchar2) -> UInt8", simd.simd_reduce_max as @Sendable (simd_uchar2) -> UInt8)
        добавить("simd.simd_reduce_max(simd_uchar3)", "UInt8", "simd.simd_reduce_max as @Sendable (simd_uchar3) -> UInt8", simd.simd_reduce_max as @Sendable (simd_uchar3) -> UInt8)
        добавить("simd.simd_reduce_max(simd_uchar32)", "UInt8", "simd.simd_reduce_max as @Sendable (simd_uchar32) -> UInt8", simd.simd_reduce_max as @Sendable (simd_uchar32) -> UInt8)
        добавить("simd.simd_reduce_max(simd_uchar4)", "UInt8", "simd.simd_reduce_max as @Sendable (simd_uchar4) -> UInt8", simd.simd_reduce_max as @Sendable (simd_uchar4) -> UInt8)
        добавить("simd.simd_reduce_max(simd_uchar64)", "UInt8", "simd.simd_reduce_max as @Sendable (simd_uchar64) -> UInt8", simd.simd_reduce_max as @Sendable (simd_uchar64) -> UInt8)
        добавить("simd.simd_reduce_max(simd_uchar8)", "UInt8", "simd.simd_reduce_max as @Sendable (simd_uchar8) -> UInt8", simd.simd_reduce_max as @Sendable (simd_uchar8) -> UInt8)
        добавить("simd.simd_reduce_max(simd_uint16)", "UInt32", "simd.simd_reduce_max as @Sendable (simd_uint16) -> UInt32", simd.simd_reduce_max as @Sendable (simd_uint16) -> UInt32)
        добавить("simd.simd_reduce_max(simd_uint2)", "UInt32", "simd.simd_reduce_max as @Sendable (simd_uint2) -> UInt32", simd.simd_reduce_max as @Sendable (simd_uint2) -> UInt32)
        добавить("simd.simd_reduce_max(simd_uint3)", "UInt32", "simd.simd_reduce_max as @Sendable (simd_uint3) -> UInt32", simd.simd_reduce_max as @Sendable (simd_uint3) -> UInt32)
        добавить("simd.simd_reduce_max(simd_uint4)", "UInt32", "simd.simd_reduce_max as @Sendable (simd_uint4) -> UInt32", simd.simd_reduce_max as @Sendable (simd_uint4) -> UInt32)
        добавить("simd.simd_reduce_max(simd_uint8)", "UInt32", "simd.simd_reduce_max as @Sendable (simd_uint8) -> UInt32", simd.simd_reduce_max as @Sendable (simd_uint8) -> UInt32)
        добавить("simd.simd_reduce_max(simd_ulong2)", "simd_ulong1", "simd.simd_reduce_max as @Sendable (simd_ulong2) -> simd_ulong1", simd.simd_reduce_max as @Sendable (simd_ulong2) -> simd_ulong1)
    }

    private mutating func часть2880() {
        добавить("simd.simd_reduce_max(simd_ulong3)", "simd_ulong1", "simd.simd_reduce_max as @Sendable (simd_ulong3) -> simd_ulong1", simd.simd_reduce_max as @Sendable (simd_ulong3) -> simd_ulong1)
        добавить("simd.simd_reduce_max(simd_ulong4)", "simd_ulong1", "simd.simd_reduce_max as @Sendable (simd_ulong4) -> simd_ulong1", simd.simd_reduce_max as @Sendable (simd_ulong4) -> simd_ulong1)
        добавить("simd.simd_reduce_max(simd_ulong8)", "simd_ulong1", "simd.simd_reduce_max as @Sendable (simd_ulong8) -> simd_ulong1", simd.simd_reduce_max as @Sendable (simd_ulong8) -> simd_ulong1)
        добавить("simd.simd_reduce_max(simd_ushort16)", "UInt16", "simd.simd_reduce_max as @Sendable (simd_ushort16) -> UInt16", simd.simd_reduce_max as @Sendable (simd_ushort16) -> UInt16)
        добавить("simd.simd_reduce_max(simd_ushort2)", "UInt16", "simd.simd_reduce_max as @Sendable (simd_ushort2) -> UInt16", simd.simd_reduce_max as @Sendable (simd_ushort2) -> UInt16)
        добавить("simd.simd_reduce_max(simd_ushort3)", "UInt16", "simd.simd_reduce_max as @Sendable (simd_ushort3) -> UInt16", simd.simd_reduce_max as @Sendable (simd_ushort3) -> UInt16)
        добавить("simd.simd_reduce_max(simd_ushort32)", "UInt16", "simd.simd_reduce_max as @Sendable (simd_ushort32) -> UInt16", simd.simd_reduce_max as @Sendable (simd_ushort32) -> UInt16)
        добавить("simd.simd_reduce_max(simd_ushort4)", "UInt16", "simd.simd_reduce_max as @Sendable (simd_ushort4) -> UInt16", simd.simd_reduce_max as @Sendable (simd_ushort4) -> UInt16)
        добавить("simd.simd_reduce_max(simd_ushort8)", "UInt16", "simd.simd_reduce_max as @Sendable (simd_ushort8) -> UInt16", simd.simd_reduce_max as @Sendable (simd_ushort8) -> UInt16)
        добавить("simd.simd_reduce_min(simd_char16)", "CChar", "simd.simd_reduce_min as @Sendable (simd_char16) -> CChar", simd.simd_reduce_min as @Sendable (simd_char16) -> CChar)
        добавить("simd.simd_reduce_min(simd_char2)", "CChar", "simd.simd_reduce_min as @Sendable (simd_char2) -> CChar", simd.simd_reduce_min as @Sendable (simd_char2) -> CChar)
        добавить("simd.simd_reduce_min(simd_char3)", "CChar", "simd.simd_reduce_min as @Sendable (simd_char3) -> CChar", simd.simd_reduce_min as @Sendable (simd_char3) -> CChar)
        добавить("simd.simd_reduce_min(simd_char32)", "CChar", "simd.simd_reduce_min as @Sendable (simd_char32) -> CChar", simd.simd_reduce_min as @Sendable (simd_char32) -> CChar)
        добавить("simd.simd_reduce_min(simd_char4)", "CChar", "simd.simd_reduce_min as @Sendable (simd_char4) -> CChar", simd.simd_reduce_min as @Sendable (simd_char4) -> CChar)
        добавить("simd.simd_reduce_min(simd_char64)", "CChar", "simd.simd_reduce_min as @Sendable (simd_char64) -> CChar", simd.simd_reduce_min as @Sendable (simd_char64) -> CChar)
        добавить("simd.simd_reduce_min(simd_char8)", "CChar", "simd.simd_reduce_min as @Sendable (simd_char8) -> CChar", simd.simd_reduce_min as @Sendable (simd_char8) -> CChar)
        добавить("simd.simd_reduce_min(simd_double2)", "Double", "simd.simd_reduce_min as @Sendable (simd_double2) -> Double", simd.simd_reduce_min as @Sendable (simd_double2) -> Double)
        добавить("simd.simd_reduce_min(simd_double3)", "Double", "simd.simd_reduce_min as @Sendable (simd_double3) -> Double", simd.simd_reduce_min as @Sendable (simd_double3) -> Double)
        добавить("simd.simd_reduce_min(simd_double4)", "Double", "simd.simd_reduce_min as @Sendable (simd_double4) -> Double", simd.simd_reduce_min as @Sendable (simd_double4) -> Double)
        добавить("simd.simd_reduce_min(simd_double8)", "Double", "simd.simd_reduce_min as @Sendable (simd_double8) -> Double", simd.simd_reduce_min as @Sendable (simd_double8) -> Double)
        добавить("simd.simd_reduce_min(simd_float16)", "Float", "simd.simd_reduce_min as @Sendable (simd_float16) -> Float", simd.simd_reduce_min as @Sendable (simd_float16) -> Float)
        добавить("simd.simd_reduce_min(simd_float2)", "Float", "simd.simd_reduce_min as @Sendable (simd_float2) -> Float", simd.simd_reduce_min as @Sendable (simd_float2) -> Float)
        добавить("simd.simd_reduce_min(simd_float3)", "Float", "simd.simd_reduce_min as @Sendable (simd_float3) -> Float", simd.simd_reduce_min as @Sendable (simd_float3) -> Float)
        добавить("simd.simd_reduce_min(simd_float4)", "Float", "simd.simd_reduce_min as @Sendable (simd_float4) -> Float", simd.simd_reduce_min as @Sendable (simd_float4) -> Float)
        добавить("simd.simd_reduce_min(simd_float8)", "Float", "simd.simd_reduce_min as @Sendable (simd_float8) -> Float", simd.simd_reduce_min as @Sendable (simd_float8) -> Float)
        #if arch(arm64)
        добавить("simd.simd_reduce_min(simd_half16)", "Float16", "simd.simd_reduce_min as @Sendable (simd_half16) -> Float16", simd.simd_reduce_min as @Sendable (simd_half16) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_min(simd_half2)", "Float16", "simd.simd_reduce_min as @Sendable (simd_half2) -> Float16", simd.simd_reduce_min as @Sendable (simd_half2) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_min(simd_half3)", "Float16", "simd.simd_reduce_min as @Sendable (simd_half3) -> Float16", simd.simd_reduce_min as @Sendable (simd_half3) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_min(simd_half32)", "Float16", "simd.simd_reduce_min as @Sendable (simd_half32) -> Float16", simd.simd_reduce_min as @Sendable (simd_half32) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_min(simd_half4)", "Float16", "simd.simd_reduce_min as @Sendable (simd_half4) -> Float16", simd.simd_reduce_min as @Sendable (simd_half4) -> Float16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_reduce_min(simd_half8)", "Float16", "simd.simd_reduce_min as @Sendable (simd_half8) -> Float16", simd.simd_reduce_min as @Sendable (simd_half8) -> Float16)
        #endif
        добавить("simd.simd_reduce_min(simd_int16)", "Int32", "simd.simd_reduce_min as @Sendable (simd_int16) -> Int32", simd.simd_reduce_min as @Sendable (simd_int16) -> Int32)
        добавить("simd.simd_reduce_min(simd_int2)", "Int32", "simd.simd_reduce_min as @Sendable (simd_int2) -> Int32", simd.simd_reduce_min as @Sendable (simd_int2) -> Int32)
        добавить("simd.simd_reduce_min(simd_int3)", "Int32", "simd.simd_reduce_min as @Sendable (simd_int3) -> Int32", simd.simd_reduce_min as @Sendable (simd_int3) -> Int32)
        добавить("simd.simd_reduce_min(simd_int4)", "Int32", "simd.simd_reduce_min as @Sendable (simd_int4) -> Int32", simd.simd_reduce_min as @Sendable (simd_int4) -> Int32)
        добавить("simd.simd_reduce_min(simd_int8)", "Int32", "simd.simd_reduce_min as @Sendable (simd_int8) -> Int32", simd.simd_reduce_min as @Sendable (simd_int8) -> Int32)
        добавить("simd.simd_reduce_min(simd_long2)", "simd_long1", "simd.simd_reduce_min as @Sendable (simd_long2) -> simd_long1", simd.simd_reduce_min as @Sendable (simd_long2) -> simd_long1)
        добавить("simd.simd_reduce_min(simd_long3)", "simd_long1", "simd.simd_reduce_min as @Sendable (simd_long3) -> simd_long1", simd.simd_reduce_min as @Sendable (simd_long3) -> simd_long1)
        добавить("simd.simd_reduce_min(simd_long4)", "simd_long1", "simd.simd_reduce_min as @Sendable (simd_long4) -> simd_long1", simd.simd_reduce_min as @Sendable (simd_long4) -> simd_long1)
        добавить("simd.simd_reduce_min(simd_long8)", "simd_long1", "simd.simd_reduce_min as @Sendable (simd_long8) -> simd_long1", simd.simd_reduce_min as @Sendable (simd_long8) -> simd_long1)
        добавить("simd.simd_reduce_min(simd_short16)", "Int16", "simd.simd_reduce_min as @Sendable (simd_short16) -> Int16", simd.simd_reduce_min as @Sendable (simd_short16) -> Int16)
        добавить("simd.simd_reduce_min(simd_short2)", "Int16", "simd.simd_reduce_min as @Sendable (simd_short2) -> Int16", simd.simd_reduce_min as @Sendable (simd_short2) -> Int16)
        добавить("simd.simd_reduce_min(simd_short3)", "Int16", "simd.simd_reduce_min as @Sendable (simd_short3) -> Int16", simd.simd_reduce_min as @Sendable (simd_short3) -> Int16)
        добавить("simd.simd_reduce_min(simd_short32)", "Int16", "simd.simd_reduce_min as @Sendable (simd_short32) -> Int16", simd.simd_reduce_min as @Sendable (simd_short32) -> Int16)
        добавить("simd.simd_reduce_min(simd_short4)", "Int16", "simd.simd_reduce_min as @Sendable (simd_short4) -> Int16", simd.simd_reduce_min as @Sendable (simd_short4) -> Int16)
        добавить("simd.simd_reduce_min(simd_short8)", "Int16", "simd.simd_reduce_min as @Sendable (simd_short8) -> Int16", simd.simd_reduce_min as @Sendable (simd_short8) -> Int16)
        добавить("simd.simd_reduce_min(simd_uchar16)", "UInt8", "simd.simd_reduce_min as @Sendable (simd_uchar16) -> UInt8", simd.simd_reduce_min as @Sendable (simd_uchar16) -> UInt8)
        добавить("simd.simd_reduce_min(simd_uchar2)", "UInt8", "simd.simd_reduce_min as @Sendable (simd_uchar2) -> UInt8", simd.simd_reduce_min as @Sendable (simd_uchar2) -> UInt8)
    }

    private mutating func часть2928() {
        добавить("simd.simd_reduce_min(simd_uchar3)", "UInt8", "simd.simd_reduce_min as @Sendable (simd_uchar3) -> UInt8", simd.simd_reduce_min as @Sendable (simd_uchar3) -> UInt8)
        добавить("simd.simd_reduce_min(simd_uchar32)", "UInt8", "simd.simd_reduce_min as @Sendable (simd_uchar32) -> UInt8", simd.simd_reduce_min as @Sendable (simd_uchar32) -> UInt8)
        добавить("simd.simd_reduce_min(simd_uchar4)", "UInt8", "simd.simd_reduce_min as @Sendable (simd_uchar4) -> UInt8", simd.simd_reduce_min as @Sendable (simd_uchar4) -> UInt8)
        добавить("simd.simd_reduce_min(simd_uchar64)", "UInt8", "simd.simd_reduce_min as @Sendable (simd_uchar64) -> UInt8", simd.simd_reduce_min as @Sendable (simd_uchar64) -> UInt8)
        добавить("simd.simd_reduce_min(simd_uchar8)", "UInt8", "simd.simd_reduce_min as @Sendable (simd_uchar8) -> UInt8", simd.simd_reduce_min as @Sendable (simd_uchar8) -> UInt8)
        добавить("simd.simd_reduce_min(simd_uint16)", "UInt32", "simd.simd_reduce_min as @Sendable (simd_uint16) -> UInt32", simd.simd_reduce_min as @Sendable (simd_uint16) -> UInt32)
        добавить("simd.simd_reduce_min(simd_uint2)", "UInt32", "simd.simd_reduce_min as @Sendable (simd_uint2) -> UInt32", simd.simd_reduce_min as @Sendable (simd_uint2) -> UInt32)
        добавить("simd.simd_reduce_min(simd_uint3)", "UInt32", "simd.simd_reduce_min as @Sendable (simd_uint3) -> UInt32", simd.simd_reduce_min as @Sendable (simd_uint3) -> UInt32)
        добавить("simd.simd_reduce_min(simd_uint4)", "UInt32", "simd.simd_reduce_min as @Sendable (simd_uint4) -> UInt32", simd.simd_reduce_min as @Sendable (simd_uint4) -> UInt32)
        добавить("simd.simd_reduce_min(simd_uint8)", "UInt32", "simd.simd_reduce_min as @Sendable (simd_uint8) -> UInt32", simd.simd_reduce_min as @Sendable (simd_uint8) -> UInt32)
        добавить("simd.simd_reduce_min(simd_ulong2)", "simd_ulong1", "simd.simd_reduce_min as @Sendable (simd_ulong2) -> simd_ulong1", simd.simd_reduce_min as @Sendable (simd_ulong2) -> simd_ulong1)
        добавить("simd.simd_reduce_min(simd_ulong3)", "simd_ulong1", "simd.simd_reduce_min as @Sendable (simd_ulong3) -> simd_ulong1", simd.simd_reduce_min as @Sendable (simd_ulong3) -> simd_ulong1)
        добавить("simd.simd_reduce_min(simd_ulong4)", "simd_ulong1", "simd.simd_reduce_min as @Sendable (simd_ulong4) -> simd_ulong1", simd.simd_reduce_min as @Sendable (simd_ulong4) -> simd_ulong1)
        добавить("simd.simd_reduce_min(simd_ulong8)", "simd_ulong1", "simd.simd_reduce_min as @Sendable (simd_ulong8) -> simd_ulong1", simd.simd_reduce_min as @Sendable (simd_ulong8) -> simd_ulong1)
        добавить("simd.simd_reduce_min(simd_ushort16)", "UInt16", "simd.simd_reduce_min as @Sendable (simd_ushort16) -> UInt16", simd.simd_reduce_min as @Sendable (simd_ushort16) -> UInt16)
        добавить("simd.simd_reduce_min(simd_ushort2)", "UInt16", "simd.simd_reduce_min as @Sendable (simd_ushort2) -> UInt16", simd.simd_reduce_min as @Sendable (simd_ushort2) -> UInt16)
        добавить("simd.simd_reduce_min(simd_ushort3)", "UInt16", "simd.simd_reduce_min as @Sendable (simd_ushort3) -> UInt16", simd.simd_reduce_min as @Sendable (simd_ushort3) -> UInt16)
        добавить("simd.simd_reduce_min(simd_ushort32)", "UInt16", "simd.simd_reduce_min as @Sendable (simd_ushort32) -> UInt16", simd.simd_reduce_min as @Sendable (simd_ushort32) -> UInt16)
        добавить("simd.simd_reduce_min(simd_ushort4)", "UInt16", "simd.simd_reduce_min as @Sendable (simd_ushort4) -> UInt16", simd.simd_reduce_min as @Sendable (simd_ushort4) -> UInt16)
        добавить("simd.simd_reduce_min(simd_ushort8)", "UInt16", "simd.simd_reduce_min as @Sendable (simd_ushort8) -> UInt16", simd.simd_reduce_min as @Sendable (simd_ushort8) -> UInt16)
        добавить("simd.simd_rsqrt(Double)", "Double", "simd.simd_rsqrt as @Sendable (Double) -> Double", simd.simd_rsqrt as @Sendable (Double) -> Double)
        добавить("simd.simd_rsqrt(Float)", "Float", "simd.simd_rsqrt as @Sendable (Float) -> Float", simd.simd_rsqrt as @Sendable (Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_rsqrt(Float16)", "Float16", "simd.simd_rsqrt as @Sendable (Float16) -> Float16", simd.simd_rsqrt as @Sendable (Float16) -> Float16)
        #endif
        добавить("simd.simd_rsqrt(simd_double2)", "simd_double2", "simd.simd_rsqrt as @Sendable (simd_double2) -> simd_double2", simd.simd_rsqrt as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_rsqrt(simd_double3)", "simd_double3", "simd.simd_rsqrt as @Sendable (simd_double3) -> simd_double3", simd.simd_rsqrt as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_rsqrt(simd_double4)", "simd_double4", "simd.simd_rsqrt as @Sendable (simd_double4) -> simd_double4", simd.simd_rsqrt as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_rsqrt(simd_double8)", "simd_double8", "simd.simd_rsqrt as @Sendable (simd_double8) -> simd_double8", simd.simd_rsqrt as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_rsqrt(simd_float16)", "simd_float16", "simd.simd_rsqrt as @Sendable (simd_float16) -> simd_float16", simd.simd_rsqrt as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_rsqrt(simd_float2)", "simd_float2", "simd.simd_rsqrt as @Sendable (simd_float2) -> simd_float2", simd.simd_rsqrt as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_rsqrt(simd_float3)", "simd_float3", "simd.simd_rsqrt as @Sendable (simd_float3) -> simd_float3", simd.simd_rsqrt as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_rsqrt(simd_float4)", "simd_float4", "simd.simd_rsqrt as @Sendable (simd_float4) -> simd_float4", simd.simd_rsqrt as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_rsqrt(simd_float8)", "simd_float8", "simd.simd_rsqrt as @Sendable (simd_float8) -> simd_float8", simd.simd_rsqrt as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_rsqrt(simd_half16)", "simd_half16", "simd.simd_rsqrt as @Sendable (simd_half16) -> simd_half16", simd.simd_rsqrt as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_rsqrt(simd_half2)", "simd_half2", "simd.simd_rsqrt as @Sendable (simd_half2) -> simd_half2", simd.simd_rsqrt as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_rsqrt(simd_half3)", "simd_half3", "simd.simd_rsqrt as @Sendable (simd_half3) -> simd_half3", simd.simd_rsqrt as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_rsqrt(simd_half32)", "simd_half32", "simd.simd_rsqrt as @Sendable (simd_half32) -> simd_half32", simd.simd_rsqrt as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_rsqrt(simd_half4)", "simd_half4", "simd.simd_rsqrt as @Sendable (simd_half4) -> simd_half4", simd.simd_rsqrt as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_rsqrt(simd_half8)", "simd_half8", "simd.simd_rsqrt as @Sendable (simd_half8) -> simd_half8", simd.simd_rsqrt as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_select(simd_double2,simd_double2,simd_long2)", "simd_double2", "simd.simd_select as @Sendable (simd_double2, simd_double2, simd_long2) -> simd_double2", simd.simd_select as @Sendable (simd_double2, simd_double2, simd_long2) -> simd_double2)
        добавить("simd.simd_select(simd_double3,simd_double3,simd_long3)", "simd_double3", "simd.simd_select as @Sendable (simd_double3, simd_double3, simd_long3) -> simd_double3", simd.simd_select as @Sendable (simd_double3, simd_double3, simd_long3) -> simd_double3)
        добавить("simd.simd_select(simd_double4,simd_double4,simd_long4)", "simd_double4", "simd.simd_select as @Sendable (simd_double4, simd_double4, simd_long4) -> simd_double4", simd.simd_select as @Sendable (simd_double4, simd_double4, simd_long4) -> simd_double4)
        добавить("simd.simd_select(simd_double8,simd_double8,simd_long8)", "simd_double8", "simd.simd_select as @Sendable (simd_double8, simd_double8, simd_long8) -> simd_double8", simd.simd_select as @Sendable (simd_double8, simd_double8, simd_long8) -> simd_double8)
        добавить("simd.simd_select(simd_float16,simd_float16,simd_int16)", "simd_float16", "simd.simd_select as @Sendable (simd_float16, simd_float16, simd_int16) -> simd_float16", simd.simd_select as @Sendable (simd_float16, simd_float16, simd_int16) -> simd_float16)
        добавить("simd.simd_select(simd_float2,simd_float2,simd_int2)", "simd_float2", "simd.simd_select as @Sendable (simd_float2, simd_float2, simd_int2) -> simd_float2", simd.simd_select as @Sendable (simd_float2, simd_float2, simd_int2) -> simd_float2)
        добавить("simd.simd_select(simd_float3,simd_float3,simd_int3)", "simd_float3", "simd.simd_select as @Sendable (simd_float3, simd_float3, simd_int3) -> simd_float3", simd.simd_select as @Sendable (simd_float3, simd_float3, simd_int3) -> simd_float3)
        добавить("simd.simd_select(simd_float4,simd_float4,simd_int4)", "simd_float4", "simd.simd_select as @Sendable (simd_float4, simd_float4, simd_int4) -> simd_float4", simd.simd_select as @Sendable (simd_float4, simd_float4, simd_int4) -> simd_float4)
        добавить("simd.simd_select(simd_float8,simd_float8,simd_int8)", "simd_float8", "simd.simd_select as @Sendable (simd_float8, simd_float8, simd_int8) -> simd_float8", simd.simd_select as @Sendable (simd_float8, simd_float8, simd_int8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_select(simd_half16,simd_half16,simd_short16)", "simd_half16", "simd.simd_select as @Sendable (simd_half16, simd_half16, simd_short16) -> simd_half16", simd.simd_select as @Sendable (simd_half16, simd_half16, simd_short16) -> simd_half16)
        #endif
    }

    private mutating func часть2976() {
        #if arch(arm64)
        добавить("simd.simd_select(simd_half2,simd_half2,simd_short2)", "simd_half2", "simd.simd_select as @Sendable (simd_half2, simd_half2, simd_short2) -> simd_half2", simd.simd_select as @Sendable (simd_half2, simd_half2, simd_short2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_select(simd_half3,simd_half3,simd_short3)", "simd_half3", "simd.simd_select as @Sendable (simd_half3, simd_half3, simd_short3) -> simd_half3", simd.simd_select as @Sendable (simd_half3, simd_half3, simd_short3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_select(simd_half32,simd_half32,simd_short32)", "simd_half32", "simd.simd_select as @Sendable (simd_half32, simd_half32, simd_short32) -> simd_half32", simd.simd_select as @Sendable (simd_half32, simd_half32, simd_short32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_select(simd_half4,simd_half4,simd_short4)", "simd_half4", "simd.simd_select as @Sendable (simd_half4, simd_half4, simd_short4) -> simd_half4", simd.simd_select as @Sendable (simd_half4, simd_half4, simd_short4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_select(simd_half8,simd_half8,simd_short8)", "simd_half8", "simd.simd_select as @Sendable (simd_half8, simd_half8, simd_short8) -> simd_half8", simd.simd_select as @Sendable (simd_half8, simd_half8, simd_short8) -> simd_half8)
        #endif
        добавить("simd.simd_sign(Double)", "Double", "simd.simd_sign as @Sendable (Double) -> Double", simd.simd_sign as @Sendable (Double) -> Double)
        добавить("simd.simd_sign(Float)", "Float", "simd.simd_sign as @Sendable (Float) -> Float", simd.simd_sign as @Sendable (Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_sign(Float16)", "Float16", "simd.simd_sign as @Sendable (Float16) -> Float16", simd.simd_sign as @Sendable (Float16) -> Float16)
        #endif
        добавить("simd.simd_sign(simd_double2)", "simd_double2", "simd.simd_sign as @Sendable (simd_double2) -> simd_double2", simd.simd_sign as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.simd_sign(simd_double3)", "simd_double3", "simd.simd_sign as @Sendable (simd_double3) -> simd_double3", simd.simd_sign as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.simd_sign(simd_double4)", "simd_double4", "simd.simd_sign as @Sendable (simd_double4) -> simd_double4", simd.simd_sign as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.simd_sign(simd_double8)", "simd_double8", "simd.simd_sign as @Sendable (simd_double8) -> simd_double8", simd.simd_sign as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.simd_sign(simd_float16)", "simd_float16", "simd.simd_sign as @Sendable (simd_float16) -> simd_float16", simd.simd_sign as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.simd_sign(simd_float2)", "simd_float2", "simd.simd_sign as @Sendable (simd_float2) -> simd_float2", simd.simd_sign as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.simd_sign(simd_float3)", "simd_float3", "simd.simd_sign as @Sendable (simd_float3) -> simd_float3", simd.simd_sign as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.simd_sign(simd_float4)", "simd_float4", "simd.simd_sign as @Sendable (simd_float4) -> simd_float4", simd.simd_sign as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.simd_sign(simd_float8)", "simd_float8", "simd.simd_sign as @Sendable (simd_float8) -> simd_float8", simd.simd_sign as @Sendable (simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_sign(simd_half16)", "simd_half16", "simd.simd_sign as @Sendable (simd_half16) -> simd_half16", simd.simd_sign as @Sendable (simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_sign(simd_half2)", "simd_half2", "simd.simd_sign as @Sendable (simd_half2) -> simd_half2", simd.simd_sign as @Sendable (simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_sign(simd_half3)", "simd_half3", "simd.simd_sign as @Sendable (simd_half3) -> simd_half3", simd.simd_sign as @Sendable (simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_sign(simd_half32)", "simd_half32", "simd.simd_sign as @Sendable (simd_half32) -> simd_half32", simd.simd_sign as @Sendable (simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_sign(simd_half4)", "simd_half4", "simd.simd_sign as @Sendable (simd_half4) -> simd_half4", simd.simd_sign as @Sendable (simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_sign(simd_half8)", "simd_half8", "simd.simd_sign as @Sendable (simd_half8) -> simd_half8", simd.simd_sign as @Sendable (simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_smoothstep(Double,Double,Double)", "Double", "simd.simd_smoothstep as @Sendable (Double, Double, Double) -> Double", simd.simd_smoothstep as @Sendable (Double, Double, Double) -> Double)
        добавить("simd.simd_smoothstep(Float,Float,Float)", "Float", "simd.simd_smoothstep as @Sendable (Float, Float, Float) -> Float", simd.simd_smoothstep as @Sendable (Float, Float, Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_smoothstep(Float16,Float16,Float16)", "Float16", "simd.simd_smoothstep as @Sendable (Float16, Float16, Float16) -> Float16", simd.simd_smoothstep as @Sendable (Float16, Float16, Float16) -> Float16)
        #endif
        добавить("simd.simd_smoothstep(simd_double2,simd_double2,simd_double2)", "simd_double2", "simd.simd_smoothstep as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2", simd.simd_smoothstep as @Sendable (simd_double2, simd_double2, simd_double2) -> simd_double2)
        добавить("simd.simd_smoothstep(simd_double3,simd_double3,simd_double3)", "simd_double3", "simd.simd_smoothstep as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3", simd.simd_smoothstep as @Sendable (simd_double3, simd_double3, simd_double3) -> simd_double3)
        добавить("simd.simd_smoothstep(simd_double4,simd_double4,simd_double4)", "simd_double4", "simd.simd_smoothstep as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4", simd.simd_smoothstep as @Sendable (simd_double4, simd_double4, simd_double4) -> simd_double4)
        добавить("simd.simd_smoothstep(simd_double8,simd_double8,simd_double8)", "simd_double8", "simd.simd_smoothstep as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8", simd.simd_smoothstep as @Sendable (simd_double8, simd_double8, simd_double8) -> simd_double8)
        добавить("simd.simd_smoothstep(simd_float16,simd_float16,simd_float16)", "simd_float16", "simd.simd_smoothstep as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16", simd.simd_smoothstep as @Sendable (simd_float16, simd_float16, simd_float16) -> simd_float16)
        добавить("simd.simd_smoothstep(simd_float2,simd_float2,simd_float2)", "simd_float2", "simd.simd_smoothstep as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2", simd.simd_smoothstep as @Sendable (simd_float2, simd_float2, simd_float2) -> simd_float2)
        добавить("simd.simd_smoothstep(simd_float3,simd_float3,simd_float3)", "simd_float3", "simd.simd_smoothstep as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3", simd.simd_smoothstep as @Sendable (simd_float3, simd_float3, simd_float3) -> simd_float3)
        добавить("simd.simd_smoothstep(simd_float4,simd_float4,simd_float4)", "simd_float4", "simd.simd_smoothstep as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4", simd.simd_smoothstep as @Sendable (simd_float4, simd_float4, simd_float4) -> simd_float4)
        добавить("simd.simd_smoothstep(simd_float8,simd_float8,simd_float8)", "simd_float8", "simd.simd_smoothstep as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8", simd.simd_smoothstep as @Sendable (simd_float8, simd_float8, simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_smoothstep(simd_half16,simd_half16,simd_half16)", "simd_half16", "simd.simd_smoothstep as @Sendable (simd_half16, simd_half16, simd_half16) -> simd_half16", simd.simd_smoothstep as @Sendable (simd_half16, simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_smoothstep(simd_half2,simd_half2,simd_half2)", "simd_half2", "simd.simd_smoothstep as @Sendable (simd_half2, simd_half2, simd_half2) -> simd_half2", simd.simd_smoothstep as @Sendable (simd_half2, simd_half2, simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_smoothstep(simd_half3,simd_half3,simd_half3)", "simd_half3", "simd.simd_smoothstep as @Sendable (simd_half3, simd_half3, simd_half3) -> simd_half3", simd.simd_smoothstep as @Sendable (simd_half3, simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_smoothstep(simd_half32,simd_half32,simd_half32)", "simd_half32", "simd.simd_smoothstep as @Sendable (simd_half32, simd_half32, simd_half32) -> simd_half32", simd.simd_smoothstep as @Sendable (simd_half32, simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_smoothstep(simd_half4,simd_half4,simd_half4)", "simd_half4", "simd.simd_smoothstep as @Sendable (simd_half4, simd_half4, simd_half4) -> simd_half4", simd.simd_smoothstep as @Sendable (simd_half4, simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_smoothstep(simd_half8,simd_half8,simd_half8)", "simd_half8", "simd.simd_smoothstep as @Sendable (simd_half8, simd_half8, simd_half8) -> simd_half8", simd.simd_smoothstep as @Sendable (simd_half8, simd_half8, simd_half8) -> simd_half8)
        #endif
        добавить("simd.simd_step(Double,Double)", "Double", "simd.simd_step as @Sendable (Double, Double) -> Double", simd.simd_step as @Sendable (Double, Double) -> Double)
        добавить("simd.simd_step(Float,Float)", "Float", "simd.simd_step as @Sendable (Float, Float) -> Float", simd.simd_step as @Sendable (Float, Float) -> Float)
        #if arch(arm64)
        добавить("simd.simd_step(Float16,Float16)", "Float16", "simd.simd_step as @Sendable (Float16, Float16) -> Float16", simd.simd_step as @Sendable (Float16, Float16) -> Float16)
        #endif
        добавить("simd.simd_step(simd_double2,simd_double2)", "simd_double2", "simd.simd_step as @Sendable (simd_double2, simd_double2) -> simd_double2", simd.simd_step as @Sendable (simd_double2, simd_double2) -> simd_double2)
        добавить("simd.simd_step(simd_double3,simd_double3)", "simd_double3", "simd.simd_step as @Sendable (simd_double3, simd_double3) -> simd_double3", simd.simd_step as @Sendable (simd_double3, simd_double3) -> simd_double3)
        добавить("simd.simd_step(simd_double4,simd_double4)", "simd_double4", "simd.simd_step as @Sendable (simd_double4, simd_double4) -> simd_double4", simd.simd_step as @Sendable (simd_double4, simd_double4) -> simd_double4)
        добавить("simd.simd_step(simd_double8,simd_double8)", "simd_double8", "simd.simd_step as @Sendable (simd_double8, simd_double8) -> simd_double8", simd.simd_step as @Sendable (simd_double8, simd_double8) -> simd_double8)
    }

    private mutating func часть3024() {
        добавить("simd.simd_step(simd_float16,simd_float16)", "simd_float16", "simd.simd_step as @Sendable (simd_float16, simd_float16) -> simd_float16", simd.simd_step as @Sendable (simd_float16, simd_float16) -> simd_float16)
        добавить("simd.simd_step(simd_float2,simd_float2)", "simd_float2", "simd.simd_step as @Sendable (simd_float2, simd_float2) -> simd_float2", simd.simd_step as @Sendable (simd_float2, simd_float2) -> simd_float2)
        добавить("simd.simd_step(simd_float3,simd_float3)", "simd_float3", "simd.simd_step as @Sendable (simd_float3, simd_float3) -> simd_float3", simd.simd_step as @Sendable (simd_float3, simd_float3) -> simd_float3)
        добавить("simd.simd_step(simd_float4,simd_float4)", "simd_float4", "simd.simd_step as @Sendable (simd_float4, simd_float4) -> simd_float4", simd.simd_step as @Sendable (simd_float4, simd_float4) -> simd_float4)
        добавить("simd.simd_step(simd_float8,simd_float8)", "simd_float8", "simd.simd_step as @Sendable (simd_float8, simd_float8) -> simd_float8", simd.simd_step as @Sendable (simd_float8, simd_float8) -> simd_float8)
        #if arch(arm64)
        добавить("simd.simd_step(simd_half16,simd_half16)", "simd_half16", "simd.simd_step as @Sendable (simd_half16, simd_half16) -> simd_half16", simd.simd_step as @Sendable (simd_half16, simd_half16) -> simd_half16)
        #endif
        #if arch(arm64)
        добавить("simd.simd_step(simd_half2,simd_half2)", "simd_half2", "simd.simd_step as @Sendable (simd_half2, simd_half2) -> simd_half2", simd.simd_step as @Sendable (simd_half2, simd_half2) -> simd_half2)
        #endif
        #if arch(arm64)
        добавить("simd.simd_step(simd_half3,simd_half3)", "simd_half3", "simd.simd_step as @Sendable (simd_half3, simd_half3) -> simd_half3", simd.simd_step as @Sendable (simd_half3, simd_half3) -> simd_half3)
        #endif
        #if arch(arm64)
        добавить("simd.simd_step(simd_half32,simd_half32)", "simd_half32", "simd.simd_step as @Sendable (simd_half32, simd_half32) -> simd_half32", simd.simd_step as @Sendable (simd_half32, simd_half32) -> simd_half32)
        #endif
        #if arch(arm64)
        добавить("simd.simd_step(simd_half4,simd_half4)", "simd_half4", "simd.simd_step as @Sendable (simd_half4, simd_half4) -> simd_half4", simd.simd_step as @Sendable (simd_half4, simd_half4) -> simd_half4)
        #endif
        #if arch(arm64)
        добавить("simd.simd_step(simd_half8,simd_half8)", "simd_half8", "simd.simd_step as @Sendable (simd_half8, simd_half8) -> simd_half8", simd.simd_step as @Sendable (simd_half8, simd_half8) -> simd_half8)
        #endif
        добавить("simd.sin(simd_double2)", "simd_double2", "simd.sin as @Sendable (simd_double2) -> simd_double2", simd.sin as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.sin(simd_double3)", "simd_double3", "simd.sin as @Sendable (simd_double3) -> simd_double3", simd.sin as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.sin(simd_double4)", "simd_double4", "simd.sin as @Sendable (simd_double4) -> simd_double4", simd.sin as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.sin(simd_double8)", "simd_double8", "simd.sin as @Sendable (simd_double8) -> simd_double8", simd.sin as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.sin(simd_float16)", "simd_float16", "simd.sin as @Sendable (simd_float16) -> simd_float16", simd.sin as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.sin(simd_float2)", "simd_float2", "simd.sin as @Sendable (simd_float2) -> simd_float2", simd.sin as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.sin(simd_float3)", "simd_float3", "simd.sin as @Sendable (simd_float3) -> simd_float3", simd.sin as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.sin(simd_float4)", "simd_float4", "simd.sin as @Sendable (simd_float4) -> simd_float4", simd.sin as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.sin(simd_float8)", "simd_float8", "simd.sin as @Sendable (simd_float8) -> simd_float8", simd.sin as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.sinh(simd_double2)", "simd_double2", "simd.sinh as @Sendable (simd_double2) -> simd_double2", simd.sinh as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.sinh(simd_double3)", "simd_double3", "simd.sinh as @Sendable (simd_double3) -> simd_double3", simd.sinh as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.sinh(simd_double4)", "simd_double4", "simd.sinh as @Sendable (simd_double4) -> simd_double4", simd.sinh as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.sinh(simd_double8)", "simd_double8", "simd.sinh as @Sendable (simd_double8) -> simd_double8", simd.sinh as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.sinh(simd_float16)", "simd_float16", "simd.sinh as @Sendable (simd_float16) -> simd_float16", simd.sinh as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.sinh(simd_float2)", "simd_float2", "simd.sinh as @Sendable (simd_float2) -> simd_float2", simd.sinh as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.sinh(simd_float3)", "simd_float3", "simd.sinh as @Sendable (simd_float3) -> simd_float3", simd.sinh as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.sinh(simd_float4)", "simd_float4", "simd.sinh as @Sendable (simd_float4) -> simd_float4", simd.sinh as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.sinh(simd_float8)", "simd_float8", "simd.sinh as @Sendable (simd_float8) -> simd_float8", simd.sinh as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.sinpi(simd_double2)", "simd_double2", "simd.sinpi as @Sendable (simd_double2) -> simd_double2", simd.sinpi as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.sinpi(simd_double3)", "simd_double3", "simd.sinpi as @Sendable (simd_double3) -> simd_double3", simd.sinpi as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.sinpi(simd_double4)", "simd_double4", "simd.sinpi as @Sendable (simd_double4) -> simd_double4", simd.sinpi as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.sinpi(simd_double8)", "simd_double8", "simd.sinpi as @Sendable (simd_double8) -> simd_double8", simd.sinpi as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.sinpi(simd_float16)", "simd_float16", "simd.sinpi as @Sendable (simd_float16) -> simd_float16", simd.sinpi as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.sinpi(simd_float2)", "simd_float2", "simd.sinpi as @Sendable (simd_float2) -> simd_float2", simd.sinpi as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.sinpi(simd_float3)", "simd_float3", "simd.sinpi as @Sendable (simd_float3) -> simd_float3", simd.sinpi as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.sinpi(simd_float4)", "simd_float4", "simd.sinpi as @Sendable (simd_float4) -> simd_float4", simd.sinpi as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.sinpi(simd_float8)", "simd_float8", "simd.sinpi as @Sendable (simd_float8) -> simd_float8", simd.sinpi as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.smoothstep(SIMD2<Double>,SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.smoothstep as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.smoothstep as @Sendable (SIMD2<Double>, SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.smoothstep(SIMD2<Float>,SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.smoothstep as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.smoothstep as @Sendable (SIMD2<Float>, SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.smoothstep(SIMD3<Double>,SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.smoothstep as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.smoothstep as @Sendable (SIMD3<Double>, SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.smoothstep(SIMD3<Float>,SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.smoothstep as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.smoothstep as @Sendable (SIMD3<Float>, SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.smoothstep(SIMD4<Double>,SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.smoothstep as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.smoothstep as @Sendable (SIMD4<Double>, SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.smoothstep(SIMD4<Float>,SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.smoothstep as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.smoothstep as @Sendable (SIMD4<Float>, SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.step(Double,Double)", "Double", "simd.step as @Sendable (Double, Double) -> Double", simd.step as @Sendable (Double, Double) -> Double)
        добавить("simd.step(Float,Float)", "Float", "simd.step as @Sendable (Float, Float) -> Float", simd.step as @Sendable (Float, Float) -> Float)
        добавить("simd.step(SIMD2<Double>,SIMD2<Double>)", "SIMD2<Double>", "simd.step as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>", simd.step as @Sendable (SIMD2<Double>, SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.step(SIMD2<Float>,SIMD2<Float>)", "SIMD2<Float>", "simd.step as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>", simd.step as @Sendable (SIMD2<Float>, SIMD2<Float>) -> SIMD2<Float>)
    }

    private mutating func часть3072() {
        добавить("simd.step(SIMD3<Double>,SIMD3<Double>)", "SIMD3<Double>", "simd.step as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>", simd.step as @Sendable (SIMD3<Double>, SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.step(SIMD3<Float>,SIMD3<Float>)", "SIMD3<Float>", "simd.step as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>", simd.step as @Sendable (SIMD3<Float>, SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.step(SIMD4<Double>,SIMD4<Double>)", "SIMD4<Double>", "simd.step as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>", simd.step as @Sendable (SIMD4<Double>, SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.step(SIMD4<Float>,SIMD4<Float>)", "SIMD4<Float>", "simd.step as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>", simd.step as @Sendable (SIMD4<Float>, SIMD4<Float>) -> SIMD4<Float>)
        добавить("simd.tan(simd_double2)", "simd_double2", "simd.tan as @Sendable (simd_double2) -> simd_double2", simd.tan as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.tan(simd_double3)", "simd_double3", "simd.tan as @Sendable (simd_double3) -> simd_double3", simd.tan as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.tan(simd_double4)", "simd_double4", "simd.tan as @Sendable (simd_double4) -> simd_double4", simd.tan as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.tan(simd_double8)", "simd_double8", "simd.tan as @Sendable (simd_double8) -> simd_double8", simd.tan as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.tan(simd_float16)", "simd_float16", "simd.tan as @Sendable (simd_float16) -> simd_float16", simd.tan as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.tan(simd_float2)", "simd_float2", "simd.tan as @Sendable (simd_float2) -> simd_float2", simd.tan as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.tan(simd_float3)", "simd_float3", "simd.tan as @Sendable (simd_float3) -> simd_float3", simd.tan as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.tan(simd_float4)", "simd_float4", "simd.tan as @Sendable (simd_float4) -> simd_float4", simd.tan as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.tan(simd_float8)", "simd_float8", "simd.tan as @Sendable (simd_float8) -> simd_float8", simd.tan as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.tanh(simd_double2)", "simd_double2", "simd.tanh as @Sendable (simd_double2) -> simd_double2", simd.tanh as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.tanh(simd_double3)", "simd_double3", "simd.tanh as @Sendable (simd_double3) -> simd_double3", simd.tanh as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.tanh(simd_double4)", "simd_double4", "simd.tanh as @Sendable (simd_double4) -> simd_double4", simd.tanh as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.tanh(simd_double8)", "simd_double8", "simd.tanh as @Sendable (simd_double8) -> simd_double8", simd.tanh as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.tanh(simd_float16)", "simd_float16", "simd.tanh as @Sendable (simd_float16) -> simd_float16", simd.tanh as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.tanh(simd_float2)", "simd_float2", "simd.tanh as @Sendable (simd_float2) -> simd_float2", simd.tanh as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.tanh(simd_float3)", "simd_float3", "simd.tanh as @Sendable (simd_float3) -> simd_float3", simd.tanh as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.tanh(simd_float4)", "simd_float4", "simd.tanh as @Sendable (simd_float4) -> simd_float4", simd.tanh as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.tanh(simd_float8)", "simd_float8", "simd.tanh as @Sendable (simd_float8) -> simd_float8", simd.tanh as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.tanpi(simd_double2)", "simd_double2", "simd.tanpi as @Sendable (simd_double2) -> simd_double2", simd.tanpi as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.tanpi(simd_double3)", "simd_double3", "simd.tanpi as @Sendable (simd_double3) -> simd_double3", simd.tanpi as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.tanpi(simd_double4)", "simd_double4", "simd.tanpi as @Sendable (simd_double4) -> simd_double4", simd.tanpi as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.tanpi(simd_double8)", "simd_double8", "simd.tanpi as @Sendable (simd_double8) -> simd_double8", simd.tanpi as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.tanpi(simd_float16)", "simd_float16", "simd.tanpi as @Sendable (simd_float16) -> simd_float16", simd.tanpi as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.tanpi(simd_float2)", "simd_float2", "simd.tanpi as @Sendable (simd_float2) -> simd_float2", simd.tanpi as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.tanpi(simd_float3)", "simd_float3", "simd.tanpi as @Sendable (simd_float3) -> simd_float3", simd.tanpi as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.tanpi(simd_float4)", "simd_float4", "simd.tanpi as @Sendable (simd_float4) -> simd_float4", simd.tanpi as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.tanpi(simd_float8)", "simd_float8", "simd.tanpi as @Sendable (simd_float8) -> simd_float8", simd.tanpi as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.tgamma(simd_double2)", "simd_double2", "simd.tgamma as @Sendable (simd_double2) -> simd_double2", simd.tgamma as @Sendable (simd_double2) -> simd_double2)
        добавить("simd.tgamma(simd_double3)", "simd_double3", "simd.tgamma as @Sendable (simd_double3) -> simd_double3", simd.tgamma as @Sendable (simd_double3) -> simd_double3)
        добавить("simd.tgamma(simd_double4)", "simd_double4", "simd.tgamma as @Sendable (simd_double4) -> simd_double4", simd.tgamma as @Sendable (simd_double4) -> simd_double4)
        добавить("simd.tgamma(simd_double8)", "simd_double8", "simd.tgamma as @Sendable (simd_double8) -> simd_double8", simd.tgamma as @Sendable (simd_double8) -> simd_double8)
        добавить("simd.tgamma(simd_float16)", "simd_float16", "simd.tgamma as @Sendable (simd_float16) -> simd_float16", simd.tgamma as @Sendable (simd_float16) -> simd_float16)
        добавить("simd.tgamma(simd_float2)", "simd_float2", "simd.tgamma as @Sendable (simd_float2) -> simd_float2", simd.tgamma as @Sendable (simd_float2) -> simd_float2)
        добавить("simd.tgamma(simd_float3)", "simd_float3", "simd.tgamma as @Sendable (simd_float3) -> simd_float3", simd.tgamma as @Sendable (simd_float3) -> simd_float3)
        добавить("simd.tgamma(simd_float4)", "simd_float4", "simd.tgamma as @Sendable (simd_float4) -> simd_float4", simd.tgamma as @Sendable (simd_float4) -> simd_float4)
        добавить("simd.tgamma(simd_float8)", "simd_float8", "simd.tgamma as @Sendable (simd_float8) -> simd_float8", simd.tgamma as @Sendable (simd_float8) -> simd_float8)
        добавить("simd.trunc(SIMD2<Double>)", "SIMD2<Double>", "simd.trunc as @Sendable (SIMD2<Double>) -> SIMD2<Double>", simd.trunc as @Sendable (SIMD2<Double>) -> SIMD2<Double>)
        добавить("simd.trunc(SIMD2<Float>)", "SIMD2<Float>", "simd.trunc as @Sendable (SIMD2<Float>) -> SIMD2<Float>", simd.trunc as @Sendable (SIMD2<Float>) -> SIMD2<Float>)
        добавить("simd.trunc(SIMD3<Double>)", "SIMD3<Double>", "simd.trunc as @Sendable (SIMD3<Double>) -> SIMD3<Double>", simd.trunc as @Sendable (SIMD3<Double>) -> SIMD3<Double>)
        добавить("simd.trunc(SIMD3<Float>)", "SIMD3<Float>", "simd.trunc as @Sendable (SIMD3<Float>) -> SIMD3<Float>", simd.trunc as @Sendable (SIMD3<Float>) -> SIMD3<Float>)
        добавить("simd.trunc(SIMD4<Double>)", "SIMD4<Double>", "simd.trunc as @Sendable (SIMD4<Double>) -> SIMD4<Double>", simd.trunc as @Sendable (SIMD4<Double>) -> SIMD4<Double>)
        добавить("simd.trunc(SIMD4<Float>)", "SIMD4<Float>", "simd.trunc as @Sendable (SIMD4<Float>) -> SIMD4<Float>", simd.trunc as @Sendable (SIMD4<Float>) -> SIMD4<Float>)
    }
}
