import Foundation
#if canImport(os)
import os
#endif
import МодельГлифа

#if canImport(Metal)
extension РастрMetal {

    public init(программа: ОпределениеОператора, сетка: Int) throws {
        let запрос = try каноническиеДанные(["сетка": сетка])
        let итог = try AutomationExecutor.выполнить(программа, вход: .текст(String(decoding: запрос, as: UTF8.self)))
        guard case .текст(let текст) = итог.результат,
              let msl = try JSONDecoder().decode([String:String].self, from: Data(текст.utf8))["msl"] else { throw Ошибка.команда }
        try self.init(msl: msl)
    }
}
#endif

public struct ДиагностикаТаблицSFNT: Error, Encodable, Sendable {
    public enum Код: String, Encodable, Sendable { case повреждение, предел }

    public let стадия: String
    public let байты: [Range<Int>]
    public let код: Код

    init(стадия: String, байты: [Range<Int>], код: Код = .повреждение) {
        self.стадия = стадия
        self.байты = байты
        self.код = код
    }
}

public struct ПроисхождениеГлифаSFNT: Encodable, Sendable {
    public struct Поле: Encodable, Sendable {
        public let имя, граф: String
        public let байты: Range<Int>
    }

    public struct ЗначениеПараметра: Encodable, Sendable {
        public let имя, граф: String
        public let значение: Int
        public let байты: Range<Int>
    }

    public struct ТаблицаПараметров: Encodable, Sendable {
        public let тег: String
        public let байты: Range<Int>
        public let поля: [ЗначениеПараметра]
        public let неразобранныеДиапазоны: [Range<Int>]
    }

    public struct Тело: Encodable, Sendable {
        public let номер: Int
        public let байты, поляLoca, контуры: Range<Int>
        public let поля: [Поле]
        public let неразобранныеДиапазоны: [Range<Int>]
    }

    public struct Ссылка: Encodable, Sendable {
        public let родитель, потомок: Int
        public let исходнаяЗапись, цель: Range<Int>
    }

    public let схема = "fum.происхождение-глифа-sfnt.3"
    public let sha256Входа: String
    public let скаляр: UInt32
    public let источникСопоставления: Range<Int>
    public let запись: КонтурыSFNT.Запись
    public let определения: [String: ПроисхождениеКаталогаSFNT.Определение]
    public let таблицыПараметров: [ТаблицаПараметров]
    public let тела: [Тело]
    public let ссылки: [Ссылка]
    public let след: [СледВызоваSFNT]
    public let пропущеноВызовов: Int
}

public struct КонтурыSFNT: Sendable {
    public enum Ошибка: Error { case повреждение, отсутствует, составной, предел }
    private static func сДиагностикой<T>(
        _ включена: Bool, _ стадия: String, _ байты: @autoclosure () -> [Range<Int>],
        _ операция: () throws -> T
    ) throws -> T {
        do { return try операция() }
        catch {
            guard включена, !(error is ДиагностикаТаблицSFNT) else { throw error }
            let код: ДиагностикаТаблицSFNT.Код = (error as? Ошибка) == .предел ? .предел : .повреждение
            throw ДиагностикаТаблицSFNT(стадия: стадия, байты: байты(), код: код)
        }
    }

    public struct Запись: Encodable, Sendable {
        public let глиф: Глиф
        public let ширина, вынос, контур: Range<Int>
        public let компоненты: [Range<Int>]
    }
    public let карта: КартаSFNT
    public let единицНаEm, числоГлифов: Int
    private let байты: [UInt8]
    private let hmtx, полных, длинаHmtx: Int
    private let адреса: [Int]
    private let началоLoca, ширинаLoca: Int
    private let таблицыПараметров: [ПроисхождениеГлифаSFNT.ТаблицаПараметров]
    private static let программаЗаголовка = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("заголовок-глифа"))
    }
    private static let программаКомпонента = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("составной-глиф"))
    }
    private static let программаИнструкций = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("инструкции-глифа"))
    }
    private static let программаПереходаКомпонента = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("переход-составного-глифа"))
    }
    private static let программаСмещений = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("смещения-глифов"))
    }
    private static let программаПараметров = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("параметры-глифов"))
    }
    private static let программаФлагов = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("флаги-точек-глифа"))
    }
    private static let программаМетрик = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("метрики-ttf"))
    }
    private static let программаКоординат = Result {
        try ОпределениеОператора.разобрать(РесурсыОпределений.прочитать("координаты-глифа"))
    }

    private struct ВходКоординат: Encodable {
        let байты: [UInt8]
        let флаги: [Int]
        let ось: Int
        let предыдущая: Int32
    }

    private struct ПорцияКоординат: Decodable {
        let прочитано: Int
        let точки: [Int32]
    }

    static func декодироватьКоординаты(_ данные: ArraySlice<UInt8>, флаги: [Int], ось: Int, диагностика: Bool = false, след: СборщикСледаSFNT? = nil) throws
        -> (точки: [Int32], конец: Int) {
        var точки: [Int32] = []
        var позиция = данные.startIndex
        точки.reserveCapacity(флаги.count)
        var конецПорции = позиция
        do {
            for начало in stride(from: 0, to: флаги.count, by: 128) {
                let группа = Array(флаги[начало..<min(начало + 128, флаги.count)])
                let октеты = Array(данные[позиция...].prefix(2 * группа.count))
                конецПорции = позиция + октеты.count
                let вход = try каноническиеДанные(ВходКоординат(байты: октеты, флаги: группа,
                    ось: ось, предыдущая: точки.last ?? 0))
                let ответ = try СборщикСледаSFNT.выполнить(программаКоординат.get(),
                    вход: .текст(String(decoding: вход, as: UTF8.self)), след: след, байты: [позиция..<конецПорции])
                guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
                let порция = try JSONDecoder().decode(ПорцияКоординат.self, from: Data(текст.utf8))
                guard (0...октеты.count).contains(порция.прочитано), порция.точки.count == группа.count + 2
                else { throw Ошибка.повреждение }
                точки.append(contentsOf: порция.точки.dropFirst().dropLast())
                позиция += порция.прочитано
            }
        } catch {
            if диагностика {
                throw ДиагностикаТаблицSFNT(стадия: ось == 0 ? "координаты-x" : "координаты-y",
                    байты: [позиция..<конецПорции])
            }
            throw Ошибка.повреждение
        }
        return (точки, позиция)
    }

    private struct ВходФлагов: Encodable {
        let байты: [UInt8]
        let осталось: Int
    }

    private struct ПорцияФлагов: Decodable {
        struct Серия: Decodable { let флаг, длина: Int }
        let позиция: Int
        let серии: [Серия]
    }

    static func декодироватьФлаги(_ данные: ArraySlice<UInt8>, количество: Int, диагностика: Bool = false, след: СборщикСледаSFNT? = nil) throws
        -> (флаги: [Int], конец: Int) {
        guard (0...65536).contains(количество) else { throw Ошибка.повреждение }
        var флаги: [Int] = []
        var позиция = данные.startIndex
        флаги.reserveCapacity(количество)
        var конецПорции = позиция
        do {
            while флаги.count < количество {
                let октеты = Array(данные[позиция...].prefix(16))
                конецПорции = позиция + октеты.count
                let вход = try каноническиеДанные(ВходФлагов(байты: октеты, осталось: количество - флаги.count))
                let ответ = try СборщикСледаSFNT.выполнить(программаФлагов.get(),
                    вход: .текст(String(decoding: вход, as: UTF8.self)), след: след, байты: [позиция..<конецПорции])
                guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
                let порция = try JSONDecoder().decode(ПорцияФлагов.self, from: Data(текст.utf8))
                guard порция.позиция > 0, порция.позиция <= октеты.count, !порция.серии.isEmpty
                else { throw Ошибка.повреждение }
                for серия in порция.серии {
                    guard серия.длина > 0, серия.длина <= количество - флаги.count else { throw Ошибка.повреждение }
                    флаги.append(contentsOf: repeatElement(серия.флаг, count: серия.длина))
                }
                позиция += порция.позиция
            }
        } catch {
            if диагностика {
                throw ДиагностикаТаблицSFNT(стадия: "флаги-точек-глифа", байты: [позиция..<конецПорции])
            }
            throw Ошибка.повреждение
        }
        return (флаги, позиция)
    }

    struct ПараметрыГлифов: Decodable, Equatable {
        struct Источник: Decodable, Equatable {
            let имя, таблица: String
            let значение: Int
            let байты: Range<Int>
        }

        let единицНаEm, форматLoca, числоГлифов, полныхМетрик, длинаLoca, длинаHmtx: Int
        let поля: [Источник]
    }

    private static func описатьТаблицыПараметров(
        _ таблицы: [(String, Range<Int>)], параметры: ПараметрыГлифов
    ) throws -> [ПроисхождениеГлифаSFNT.ТаблицаПараметров] {
        let теги = Set(таблицы.map(\.0))
        guard параметры.поля.allSatisfy({ теги.contains($0.таблица) }) else { throw Ошибка.повреждение }
        return try таблицы.map { тег, байты in
            var поля: [ПроисхождениеГлифаSFNT.ЗначениеПараметра] = []
            var остаток: [Range<Int>] = []
            var конец = байты.lowerBound
            let источники = параметры.поля.filter { $0.таблица == тег }
                .sorted { $0.байты.lowerBound < $1.байты.lowerBound }
            for поле in источники {
                guard поле.байты.lowerBound >= 0, поле.байты.upperBound <= байты.count,
                      !поле.байты.isEmpty else { throw Ошибка.повреждение }
                let диапазон = (байты.lowerBound + поле.байты.lowerBound)..<(байты.lowerBound + поле.байты.upperBound)
                guard диапазон.lowerBound >= конец else { throw Ошибка.повреждение }
                if конец < диапазон.lowerBound { остаток.append(конец..<диапазон.lowerBound) }
                поля.append(.init(имя: поле.имя, граф: "параметры-глифов", значение: поле.значение, байты: диапазон))
                конец = диапазон.upperBound
            }
            if конец < байты.upperBound { остаток.append(конец..<байты.upperBound) }
            return .init(тег: тег, байты: байты, поля: поля, неразобранныеДиапазоны: остаток)
        }
    }

    static func параметрыГлифов(head: ArraySlice<UInt8>, maxp: ArraySlice<UInt8>,
                                hhea: ArraySlice<UInt8>, след: СборщикСледаSFNT? = nil) throws -> ПараметрыГлифов {
        let префиксы = [head.prefix(54), maxp.prefix(6), hhea.prefix(36)]
        return try прочитатьПараметрыГлифов([
            "head": Array(префиксы[0]), "maxp": Array(префиксы[1]), "hhea": Array(префиксы[2])
        ], след: след, байты: префиксы.map { $0.startIndex..<$0.endIndex })
    }

    private struct ВходКоличестваГлифов: Encodable {
        let maxp: [UInt8]
        let толькоКоличество = true
    }

    static func числоГлифов(maxp: ArraySlice<UInt8>) throws -> Int {
        try прочитатьПараметрыГлифов(ВходКоличестваГлифов(maxp: Array(maxp.prefix(6))))
    }

    private static func прочитатьПараметрыГлифов<Вход: Encodable, Выход: Decodable>(
        _ запрос: Вход, след: СборщикСледаSFNT? = nil, байты: [Range<Int>] = []
    ) throws -> Выход {
        do {
            let вход = try каноническиеДанные(запрос)
            let ответ = try СборщикСледаSFNT.выполнить(программаПараметров.get(),
                вход: .текст(String(decoding: вход, as: UTF8.self)), след: след, байты: байты)
            guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
            return try JSONDecoder().decode(Выход.self, from: Data(текст.utf8))
        } catch {
            throw Ошибка.повреждение
        }
    }

    private enum ФорматСмещений: Int {
        case короткийLoca, длинныйLoca, концыКонтуров

        var ширина: Int { self == .длинныйLoca ? 4 : 2 }
        var предыдущее: Int { self == .концыКонтуров ? -1 : 0 }
    }

    private struct ПорцияСмещений: Encodable {
        let формат, предел, предыдущее: Int
        let записи: [[UInt8]]
    }

    static func смещенияГлифов(_ данные: ArraySlice<UInt8>, формат: Int, предел: Int, диагностика: Bool = false, след: СборщикСледаSFNT? = nil) throws -> [Int] {
        guard let вид = ФорматСмещений(rawValue: формат), вид != .концыКонтуров
        else { throw Ошибка.повреждение }
        return try разобратьСмещения(данные, формат: вид, предел: предел, стадия: диагностика ? "loca" : nil, след: след)
    }

    static func концыКонтуров(_ данные: ArraySlice<UInt8>, диагностика: Bool = false, след: СборщикСледаSFNT? = nil) throws -> [Int] {
        if данные.isEmpty { return [] }
        return try разобратьСмещения(данные, формат: .концыКонтуров, предел: 65535, стадия: диагностика ? "endPtsOfContours" : nil, след: след)
    }

    private static func разобратьСмещения(_ данные: ArraySlice<UInt8>, формат: ФорматСмещений,
                                          предел: Int, стадия: String?, след: СборщикСледаSFNT?) throws -> [Int] {
        let ширина = формат.ширина
        guard !данные.isEmpty, данные.count.isMultiple(of: ширина) else { throw Ошибка.повреждение }
        var смещения: [Int] = []
        смещения.reserveCapacity(данные.count / ширина)
        var окно = данные.startIndex..<данные.endIndex
        do {
            let программа = try программаСмещений.get()
            for начало in stride(from: данные.startIndex, to: данные.endIndex, by: 128 * ширина) {
                let конец = min(начало + 128 * ширина, данные.endIndex)
                окно = начало..<конец
                let записи = stride(from: начало, to: конец, by: ширина).map {
                    Array(данные[$0..<($0 + ширина)])
                }
                let вход = try каноническиеДанные(ПорцияСмещений(формат: формат.rawValue, предел: предел,
                    предыдущее: смещения.last ?? формат.предыдущее, записи: записи))
                let ответ = try СборщикСледаSFNT.выполнить(программа,
                    вход: .текст(String(decoding: вход, as: UTF8.self)), след: след, байты: [окно])
                guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
                let порция = try JSONDecoder().decode([Int].self, from: Data(текст.utf8))
                guard порция.count == записи.count else { throw Ошибка.повреждение }
                смещения.append(contentsOf: порция)
            }
        } catch {
            if let стадия { throw ДиагностикаТаблицSFNT(стадия: стадия, байты: [окно]) }
            throw Ошибка.повреждение
        }
        return смещения
    }

    struct СостояниеКомпонентов: Codable, Equatable {
        let позиция: Int
        let ещё, инструкции, занятыМетрики: Bool
    }

    struct ОбходКомпонента: Encodable {
        let путь: [Int]
        let числоГлифов, компонентов: Int
    }

    private struct ВыходПереходаКомпонента: Decodable {
        enum Допуск: String, Decodable { case принят, повреждение, предел }
        let допуск: Допуск
        let состояние: СостояниеКомпонентов
    }

    private struct ВходПереходаКомпонента: Encodable {
        let состояние: СостояниеКомпонентов
        let поля: [Int]
        let метрики: [[Int32]]
        let обход: ОбходКомпонента
    }

    static func перейтиКомпонент(_ состояние: СостояниеКомпонентов, поля: [Int],
                                 метрики: [[Int32]], обход: ОбходКомпонента, след: СборщикСледаSFNT? = nil,
                                 байты: [Range<Int>] = []) throws -> СостояниеКомпонентов {
        let вход = try каноническиеДанные(ВходПереходаКомпонента(
            состояние: состояние, поля: поля, метрики: метрики, обход: обход))
        let переход: ВыходПереходаКомпонента
        do {
            let ответ = try СборщикСледаSFNT.выполнить(программаПереходаКомпонента.get(),
                вход: .текст(String(decoding: вход, as: UTF8.self)), след: след, байты: байты)
            guard case .текст(let текст) = ответ.результат else { throw Ошибка.составной }
            переход = try JSONDecoder().decode(ВыходПереходаКомпонента.self, from: Data(текст.utf8))
        } catch {
            throw Ошибка.составной
        }
        switch переход.допуск {
        case .принят: return переход.состояние
        case .повреждение: throw Ошибка.повреждение
        case .предел: throw Ошибка.предел
        }
    }

    static func диапазонИнструкций(_ данные: ArraySlice<UInt8>, след: СборщикСледаSFNT? = nil) throws -> Range<Int> {
        let вход = try каноническиеДанные([данные.count] + данные.prefix(2).map(Int.init))
        do {
            let ответ = try СборщикСледаSFNT.выполнить(программаИнструкций.get(),
                вход: .текст(String(decoding: вход, as: UTF8.self)), след: след,
                байты: [данные.startIndex..<min(данные.startIndex + 2, данные.endIndex)])
            guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
            let конец = try JSONDecoder().decode(Int.self, from: Data(текст.utf8))
            guard конец >= 2, конец <= данные.count else { throw Ошибка.повреждение }
            return (данные.startIndex + 2)..<(данные.startIndex + конец)
        } catch {
            throw Ошибка.повреждение
        }
    }

    static func разобратьКомпонент(_ байты: ArraySlice<UInt8>, след: СборщикСледаSFNT? = nil) throws -> [Int] {
        let вход = try каноническиеДанные(Array(байты.prefix(8)))
        let результат = try СборщикСледаSFNT.выполнить(программаКомпонента.get(),
            вход: .текст("[\(String(decoding: вход, as: UTF8.self)),0]"), след: след,
            байты: [байты.startIndex..<min(байты.startIndex + 8, байты.endIndex)])
        guard case .текст(let текст) = результат.результат else { throw Ошибка.составной }
        let поля = try JSONDecoder().decode([Int].self, from: Data(текст.utf8))
        guard поля.count == 7, (6...8).contains(поля[3]), поля[3] <= байты.count
        else { throw Ошибка.составной }
        return поля
    }

    public init(_ байты: [UInt8]) throws {
        try self.init(байты, диагностика: false)
    }

    public static func прочитатьСПроисхождением(
        _ байты: [UInt8], скаляр: Unicode.Scalar, профиль: ((ЗамерИсполнения) -> Void)? = nil
    ) throws -> ПроисхождениеГлифаSFNT {
        let след = СборщикСледаSFNT(профиль: профиль)
        return try Self(байты, диагностика: true, след: след).прочитатьСПроисхождением(скаляр, след: след)
    }

    private init(_ байты: [UInt8], диагностика: Bool, след: СборщикСледаSFNT? = nil) throws {
        try Self.сДиагностикой(диагностика, "размер-шрифта", [0..<байты.count]) {
            guard байты.count <= 64 * 1024 * 1024 else { throw Ошибка.предел }
        }
        let каталог = try ОператорРазбораSFNT.выполнить(байты, диагностика: диагностика, след: след)
        func таблица(_ тег: String, _ минимум: Int) throws -> Range<Int> {
            let запись = каталог.таблицы.first { $0.тег == тег }
            return try Self.сДиагностикой(диагностика, тег, запись.map { [$0.длина.диапазонИсходныхБайтов] } ?? []) {
                guard let запись, запись.длина.значение >= минимум else { throw Ошибка.повреждение }
                return Int(запись.диапазонДанных.lowerBound)..<Int(запись.диапазонДанных.upperBound)
            }
        }
        let head = try таблица("head", 0)
        let maxp = try таблица("maxp", 0)
        let hhea = try таблица("hhea", 0)
        let параметры = try Self.сДиагностикой(диагностика, "параметры-глифов",
            [head.lowerBound..<min(head.lowerBound + 54, head.upperBound),
             maxp.lowerBound..<min(maxp.lowerBound + 6, maxp.upperBound),
             hhea.lowerBound..<min(hhea.lowerBound + 36, hhea.upperBound)]) {
            try Self.параметрыГлифов(head: байты[head], maxp: байты[maxp], hhea: байты[hhea], след: след)
        }
        таблицыПараметров = try Self.описатьТаблицыПараметров(
            [("head", head), ("maxp", maxp), ("hhea", hhea)], параметры: параметры)
        длинаHmtx = параметры.длинаHmtx
        hmtx = try таблица("hmtx", длинаHmtx).lowerBound
        let loca = try таблица("loca", параметры.длинаLoca).lowerBound
        let glyf = try таблица("glyf", 0)
        let смещения = try Self.смещенияГлифов(байты[loca..<(loca + параметры.длинаLoca)],
            формат: параметры.форматLoca, предел: glyf.count, диагностика: диагностика, след: след)
        let формат4 = try Self.сДиагностикой(диагностика, "каталог-cmap", [(try? таблица("cmap", 0))].compactMap { $0 }) {
            try КартаSFNT.подтаблицаФормата4(байты, каталог: каталог, след: след, диагностика: диагностика)
        }
        карта = try Self.сДиагностикой(диагностика, "cmap4", [формат4]) {
            try КартаSFNT(байты, формат4: формат4, числоГлифов: параметры.числоГлифов, след: след, диагностика: диагностика)
        }
        self.байты = байты
        self.адреса = смещения.map { glyf.lowerBound + $0 }
        началоLoca = loca
        ширинаLoca = параметры.длинаLoca / смещения.count
        единицНаEm = параметры.единицНаEm
        числоГлифов = параметры.числоГлифов
        полных = параметры.полныхМетрик
    }

    private struct ВходАдресовМетрик: Encodable {
        let число, полных: Int
        let номера: [UInt16]
        let толькоАдреса = true
    }

    private struct АдресаМетрик: Decodable {
        let номер: UInt16
        let пШ, пВ: Int
    }

    private func адресаМетрик(_ номера: [UInt16], след: СборщикСледаSFNT? = nil) throws -> [АдресаМетрик] {
        guard номера.allSatisfy({ Int($0) < числоГлифов }) else { throw Ошибка.отсутствует }
        let вход = ВходАдресовМетрик(число: числоГлифов, полных: полных, номера: номера)
        let выход: [АдресаМетрик] = try Self.выполнитьГрафМетрик(вход, программа: Self.программаМетрик.get(), след: след)
        guard выход.map(\.номер) == номера,
              выход.allSatisfy({ (0...(длинаHmtx - 2)).contains($0.пШ) && (0...(длинаHmtx - 2)).contains($0.пВ) })
        else { throw Ошибка.повреждение }
        return выход
    }

    private func адресаМетрик(_ i: Int, след: СборщикСледаSFNT? = nil) throws -> АдресаМетрик {
        guard let номер = UInt16(exactly: i) else { throw Ошибка.отсутствует }
        guard let адреса = try адресаМетрик([номер], след: след).first else { throw Ошибка.повреждение }
        return адреса
    }

    public func метрики(_ i: Int) throws -> МетрикиГлифа {
        try метрики(адресаМетрик(i))
    }

    private func метрики(_ адреса: АдресаМетрик, след: СборщикСледаSFNT? = nil) throws -> МетрикиГлифа {
        let (w, b) = (hmtx + адреса.пШ, hmtx + адреса.пВ)
        let запись = Array(байты[w..<(w + 2)]) + байты[b..<(b + 2)]
        let вход = ВходМетрик(число: 1, полных: 1, байты: запись, номера: [0])
        guard let ответ = try Self.вычислитьМетрики(вход, программа: Self.программаМетрик.get(), след: след,
            байты: [w..<(w + 2), b..<(b + 2)]).first,
              ответ.пШ == 0, ответ.пВ == 2 else { throw Ошибка.повреждение }
        return ответ.метрики
    }
    public func прочитать(_ символ: Unicode.Scalar) throws -> Запись {
        guard let i = карта.глиф(символ), i != 0 else { throw Ошибка.отсутствует }
        return try прочитать(номер: Int(i))
    }
    public func прочитать(номер i: Int) throws -> Запись {
        let адреса = try адресаМетрик(i)
        return try прочитать(адреса, метрики: метрики(адреса))
    }
    public func прочитатьСПроисхождением(_ символ: Unicode.Scalar) throws -> ПроисхождениеГлифаSFNT {
        try прочитатьСПроисхождением(символ, след: СборщикСледаSFNT())
    }

    private func прочитатьСПроисхождением(_ символ: Unicode.Scalar, след: СборщикСледаSFNT) throws -> ПроисхождениеГлифаSFNT {
        guard let номер = карта.глиф(символ), номер != 0, let слово = карта.источник(символ)
        else { throw Ошибка.отсутствует }
        let адреса = try Self.сДиагностикой(true, "адреса-hmtx", [hmtx..<(hmtx + длинаHmtx)]) {
            try адресаМетрик(Int(номер), след: след)
        }
        let ширина = hmtx + адреса.пШ
        let вынос = hmtx + адреса.пВ
        let метрики = try Self.сДиагностикой(true, "метрики-ttf", [ширина..<(ширина + 2), вынос..<(вынос + 2)]) {
            try self.метрики(адреса, след: след)
        }
        var тела: [ПроисхождениеГлифаSFNT.Тело] = []
        var ссылки: [ПроисхождениеГлифаSFNT.Ссылка] = []
        let запись = try прочитать(адреса, метрики: метрики,
            тело: { тела.append($0) }, ссылка: { ссылки.append($0) }, след: след)
        let именаГрафов = [
            "каталог-sfnt", "каталог-cmap", "заголовок-cmap4", "сегменты-cmap4", "сопоставления-cmap4",
            "параметры-глифов", "метрики-ttf", "смещения-глифов", "заголовок-глифа", "составной-глиф",
            "переход-составного-глифа", "инструкции-глифа", "флаги-точек-глифа", "координаты-глифа",
        ]
        let определения = try след.измерить("манифест-определений") {
            try Dictionary(uniqueKeysWithValues: именаГрафов.map { имя in
                let данные = try РесурсыОпределений.прочитать(имя)
                let программа = try ОпределениеОператора.разобрать(данные)
                let запись = ПроисхождениеКаталогаSFNT.Определение(
                    идентификатор: программа.идентификатор, версия: программа.версия, sha256: sha256Hex(данные))
                return (имя, запись)
            })
        }
        return .init(sha256Входа: sha256Hex(Data(байты)), скаляр: символ.value, источникСопоставления: слово,
            запись: запись, определения: определения, таблицыПараметров: таблицыПараметров, тела: тела, ссылки: ссылки,
            след: след.вызовы, пропущеноВызовов: след.пропущено)
    }

    private func прочитать(
        _ поля: АдресаМетрик, метрики: МетрикиГлифа,
        тело: ((ПроисхождениеГлифаSFNT.Тело) -> Void)? = nil,
        ссылка: ((ПроисхождениеГлифаSFNT.Ссылка) -> Void)? = nil, след: СборщикСледаSFNT? = nil
    ) throws -> Запись {
        let i = Int(поля.номер)
        let (w, b) = (hmtx + поля.пШ, hmtx + поля.пВ)
        let r = адреса[i]..<адреса[i+1]
        var контуры: [КонтурГлифа] = [], компоненты: [Range<Int>] = []
        var путь: [Int] = [], точек = 0
        var простые: [Int: (контуры: [КонтурГлифа], поля: [ПроисхождениеГлифаSFNT.Поле], остаток: [Range<Int>])] = [:]
        let диагностика = тело != nil
        func собрать(_ j: Int, _ x: Int32, _ y: Int32) throws {
            путь.append(j)
            defer { путь.removeLast() }
            let область = адреса[j]..<адреса[j+1]
            if путь.count > 1 { компоненты.append(область) }
            let данные = байты[область]
            let первыйКонтур = контуры.count
            var источники: [ПроисхождениеГлифаSFNT.Поле] = []
            var остаток: [Range<Int>] = []
            func сохранитьТело() {
                let начало = началоLoca + j * ширинаLoca
                тело?(.init(номер: j, байты: область, поляLoca: начало..<(начало + 2 * ширинаLoca),
                    контуры: первыйКонтур..<контуры.count, поля: источники, неразобранныеДиапазоны: остаток))
            }
            func добавитьКонтуры(_ разобранные: [КонтурГлифа]) throws {
                for контур in разобранные {
                    try Self.сДиагностикой(диагностика, "точки-глифа", [область]) {
                        guard контур.точки.count <= 65536 - точек else { throw Ошибка.предел }
                    }
                    let точки = контур.точки.map { t in
                        defer { точек += 1 }
                        return ТочкаГлифа(идентификатор: .init(UInt32(точек)),
                                          икс: t.икс + x, игрек: t.игрек + y, наКривой: t.наКривой)
                    }
                    контуры.append(.init(идентификатор: .init(UInt32(контуры.count)), точки: точки))
                }
            }
            if let повтор = простые[j] {
                источники = повтор.поля
                остаток = повтор.остаток
                try добавитьКонтуры(повтор.контуры)
                сохранитьТело()
                return
            }
            guard !данные.isEmpty else { сохранитьТело(); return }
            let заголовок = try Self.сДиагностикой(диагностика, "заголовок-глифа",
                [область.lowerBound..<min(область.lowerBound + 10, область.upperBound)]) {
                try Self.прочитатьЗаголовок(данные, след: след)
            }
            if тело != nil {
                let начало = область.lowerBound
                источники.append(.init(имя: "numberOfContours", граф: "заголовок-глифа", байты: начало..<(начало + 2)))
                остаток.append((начало + 2)..<(начало + заголовок.начало))
            }
            if заголовок.составной {
                var состояние = СостояниеКомпонентов(позиция: область.lowerBound + заголовок.начало, ещё: true,
                    инструкции: false, занятыМетрики: false)
                repeat {
                    guard состояние.позиция <= область.upperBound else { throw Ошибка.повреждение }
                    let начало = состояние.позиция
                    let поля = try Self.сДиагностикой(диагностика, "составной-глиф",
                        [начало..<min(начало + 8, область.upperBound)]) {
                        try Self.разобратьКомпонент(байты[начало..<область.upperBound], след: след)
                    }
                    let номер = поля[0]
                    let переход = try Self.сДиагностикой(диагностика, "переход-составного-глифа",
                        [начало..<(начало + поля[3])]) {
                        var меры: [[Int32]] = []
                        if поля[6] == 1, !состояние.занятыМетрики {
                            let родительские = try j == i ? метрики : self.метрики(адресаМетрик(j, след: след), след: след)
                            let дочерние = try self.метрики(адресаМетрик(номер, след: след), след: след)
                            меры = [родительские, дочерние].map { [$0.ширинаПродвижения, $0.левыйБоковойВынос] }
                        }
                        return try Self.перейтиКомпонент(состояние, поля: поля, метрики: меры,
                            обход: .init(путь: путь, числоГлифов: числоГлифов, компонентов: компоненты.count),
                            след: след, байты: [начало..<(начало + поля[3])])
                    }
                    guard переход.позиция > состояние.позиция, переход.позиция <= область.upperBound
                    else { throw Ошибка.повреждение }
                    let записьКомпонента = состояние.позиция..<переход.позиция
                    ссылка?(.init(родитель: j, потомок: номер, исходнаяЗапись: записьКомпонента,
                        цель: адреса[номер]..<адреса[номер + 1]))
                    состояние = переход
                    try собрать(номер, x + Int32(поля[1]), y + Int32(поля[2]))
                } while состояние.ещё
                var конец = состояние.позиция
                if состояние.инструкции {
                    let инструкции = try Self.сДиагностикой(диагностика, "инструкции-глифа",
                        [конец..<min(конец + 2, область.upperBound)]) {
                        try Self.диапазонИнструкций(байты[конец..<область.upperBound], след: след)
                    }
                    if тело != nil {
                        источники.append(.init(имя: "instructionLength", граф: "инструкции-глифа",
                            байты: конец..<инструкции.lowerBound))
                        if !инструкции.isEmpty { остаток.append(инструкции) }
                    }
                    конец = инструкции.upperBound
                }
                if тело != nil && конец < область.upperBound { остаток.append(конец..<область.upperBound) }
                сохранитьТело()
                return
            }
            let наблюдать: (([ПроисхождениеГлифаSFNT.Поле], [Range<Int>]) -> Void)? = тело == nil ? nil : {
                источники.append(contentsOf: $0)
                остаток.append(contentsOf: $1)
            }
            let разобранные = try Self.разобратьПростой(данные, заголовок: заголовок, наблюдать: наблюдать, след: след)
            try добавитьКонтуры(разобранные)
            if путь.count > 1 { простые[j] = (разобранные, источники, остаток) }
            сохранитьТело()
        }
        try собрать(i, 0, 0)
        let глиф = Глиф(идентификатор: .init(UInt32(i)), метрики: метрики,
                         контурнаяМодель: .init(контуры: контуры))
        return Запись(глиф: глиф, ширина: w..<(w+2), вынос: b..<(b+2), контур: r, компоненты: компоненты)
    }
    private struct ВходМетрик: Encodable {
        let число, полных: Int
        let байты: [UInt8]
        let номера: [UInt16]
    }
    private struct ВыходМетрик: Decodable {
        let номер, ширина: UInt16
        let вынос: Int16
        let пШ, пВ: Int

        var метрики: МетрикиГлифа {
            .init(ширинаПродвижения: Int32(ширина), левыйБоковойВынос: Int32(вынос))
        }
    }

    private static func вычислитьМетрики(_ вход: ВходМетрик, программа: ОпределениеОператора,
                                         след: СборщикСледаSFNT? = nil, байты: [Range<Int>] = []) throws
        -> [ВыходМетрик] {
        let выход: [ВыходМетрик] = try выполнитьГрафМетрик(вход, программа: программа, след: след, байты: байты)
        guard выход.map(\.номер) == вход.номера else { throw Ошибка.повреждение }
        return выход
    }

    private static func выполнитьГрафМетрик<Вход: Encodable, Выход: Decodable>(
        _ вход: Вход, программа: ОпределениеОператора, след: СборщикСледаSFNT?, байты: [Range<Int>] = []
    ) throws -> Выход {
        let данные = try каноническиеДанные(вход)
        let итог = try СборщикСледаSFNT.выполнить(программа, вход: .текст(String(decoding: данные, as: UTF8.self)),
            след: след, байты: байты)
        guard case .текст(let текст) = итог.результат else { throw Ошибка.повреждение }
        return try JSONDecoder().decode(Выход.self, from: Data(текст.utf8))
    }

    public func модель(_ строка: String, метрики программа: ОпределениеОператора) throws -> МодельРедактированияГлифов {
        try модель(строка, метрики: программа, повтор: [:])
    }

    // Повтор ограничен предыдущим кадром того же рендера, шрифта и графа.
    func модель(_ строка: String, метрики программа: ОпределениеОператора,
                повтор: [UInt16: Глиф]) throws -> МодельРедактированияГлифов {
        guard строка.unicodeScalars.count <= 4096 else { throw Ошибка.предел }
        let номера = try Set(строка.unicodeScalars.map { символ in
            guard let i = карта.глиф(символ), i != 0 else { throw Ошибка.отсутствует }
            return i
        }).filter { повтор[$0] == nil }.sorted()
        guard длинаHmtx <= 8000 else { throw Ошибка.предел }
        let таблица = Array(байты[hmtx..<(hmtx + длинаHmtx)])
        var ответы: [UInt16: (АдресаМетрик, МетрикиГлифа)] = [:]
        for i in stride(from: 0, to: номера.count, by: 32) {
            let группа = Array(номера[i..<min(i + 32, номера.count)])
            let вход = ВходМетрик(число: числоГлифов, полных: полных, байты: таблица, номера: группа)
            let адреса = try адресаМетрик(группа)
            let записи = try Self.вычислитьМетрики(вход, программа: программа)
            for (поля, запись) in zip(адреса, записи) {
                guard запись.пШ == поля.пШ, запись.пВ == поля.пВ else { throw Ошибка.повреждение }
                ответы[запись.номер] = (поля, запись.метрики)
            }
        }
        let данные = ответы
        @Sendable func прочитатьГлиф(_ номер: UInt16) throws -> Глиф {
            if let глиф = повтор[номер] { return глиф }
            guard let ответ = данные[номер] else { throw Ошибка.отсутствует }
            return try прочитать(ответ.0, метрики: ответ.1).глиф
        }
        guard Self.размерыГруппы.contains(номера.count) else {
            return try собратьМодель(строка, вычислить: прочитатьГлиф)
        }
        // Ошибки извлекаются при сборке в порядке скаляров, включая проверку лимита точек.
        let результаты = Self.группаГлифов(номера, вычислить: прочитатьГлиф)
        let новые = Dictionary(uniqueKeysWithValues: zip(номера, результаты))
        return try собратьМодель(строка) { номер in
            if let ответ = новые[номер] { return try ответ.get() }
            return try прочитатьГлиф(номер)
        }
    }

    static let размерыГруппы = 2...8

    static func группаКонтуров(_ линии: [[[Int]]], программа: ОпределениеОператора) -> [Result<[[Int]], Error>] {
        let предел = размерыГруппы.upperBound
        var итог = [Result<[[Int]], Error>]()
        for i in stride(from: 0, to: линии.count, by: предел) {
            let часть = Array(линии[i..<min(i + предел, линии.count)])
            итог += группаГлифов(часть) { try команды($0, программа: программа) }
        }
        return итог
    }

    static func группаГлифов<Вход: Sendable, T: Sendable>(_ номера: [Вход],
        вычислить: @Sendable (Вход) throws -> T) -> [Result<T, Error>] {
        #if canImport(os)
        if Self.размерыГруппы.contains(номера.count) {
            let ячейки = номера.map { _ in OSAllocatedUnfairLock(initialState: Result<T, Error>.failure(Ошибка.повреждение)) }
            DispatchQueue.concurrentPerform(iterations: номера.count) { i in
                let ответ = Result { try вычислить(номера[i]) }
                ячейки[i].withLock { $0 = ответ }
            }
            return ячейки.map { $0.withLock { $0 } }
        }
        #endif
        return номера.map { номер in Result { try вычислить(номер) } }
    }

    public func модель(_ строка: String) throws -> МодельРедактированияГлифов {
        try собратьМодель(строка) { try прочитать(номер: Int($0)).глиф }
    }

    private func собратьМодель(_ строка: String, вычислить: (UInt16) throws -> Глиф) throws -> МодельРедактированияГлифов {
        guard строка.unicodeScalars.count <= 4096 else { throw Ошибка.предел }
        var глифы = [UInt16: Глиф](), связи: [СопоставлениеСкалярногоЗначения] = []
        var точек = 0
        for символ in Set(строка.unicodeScalars).sorted() {
            guard let i = карта.глиф(символ), i != 0 else { throw Ошибка.отсутствует }
            if глифы[i] == nil {
                let глиф = try вычислить(i)
                точек += глиф.контурнаяМодель.контуры.reduce(0) { $0 + $1.точки.count }
                guard точек <= 262144 else { throw Ошибка.предел }
                глифы[i] = глиф
            }
            связи.append(.init(скаляр: Скаляр(символ.value)!, идентификаторГлифа: .init(UInt32(i))))
        }
        return try МодельРедактированияГлифов(глифы: Array(глифы.values), сопоставления: связи)
    }

    /// Точки x, y, флаг. Геометрия и порядок команд вычисляются графом FUMA.
    public static func команды(_ точки: [[Int]], программа: ОпределениеОператора) throws -> [[Int]] {
        guard (1...256).contains(точки.count), точки.allSatisfy({
            $0.count == 3 && Int32(exactly: $0[0]) != nil && Int32(exactly: $0[1]) != nil && (0...1).contains($0[2])
        }) else { throw Ошибка.предел }
        let вход = точки.enumerated().map { $0.element + [$0.offset] }
        let данные = try каноническиеДанные(вход)
        let итог = try AutomationExecutor.выполнить(программа, вход: .текст(String(decoding: данные, as: UTF8.self)))
        guard case .текст(let текст) = итог.результат else { throw Ошибка.повреждение }
        let команды = try JSONDecoder().decode([[Int]].self, from: Data(текст.utf8))
        guard команды.count == точки.count + 2, команды[0].first == 0,
              команды[0].count == 3, команды.last == [3],
              команды.dropFirst().dropLast().allSatisfy({
                  ($0.first == 1 && $0.count == 3) || ($0.first == 2 && $0.count == 5)
              }) else { throw Ошибка.повреждение }
        return команды
    }

    private struct ЗаголовокГлифа: Decodable {
        let составной: Bool
        let начало, конецКонтуров: Int
    }

    private static func прочитатьЗаголовок(_ данные: ArraySlice<UInt8>, след: СборщикСледаSFNT? = nil) throws -> ЗаголовокГлифа {
        do {
            let вход = try каноническиеДанные([данные.count] + данные.prefix(2).map(Int.init))
            let ответ = try СборщикСледаSFNT.выполнить(программаЗаголовка.get(),
                вход: .текст(String(decoding: вход, as: UTF8.self)), след: след,
                байты: [данные.startIndex..<min(данные.startIndex + 2, данные.endIndex)])
            guard case .текст(let текст) = ответ.результат else { throw Ошибка.повреждение }
            return try JSONDecoder().decode(ЗаголовокГлифа.self, from: Data(текст.utf8))
        } catch {
            throw Ошибка.повреждение
        }
    }

    static func разобрать(_ данные: ArraySlice<UInt8>) throws -> [КонтурГлифа] {
        if данные.isEmpty { return [] }
        let заголовок = try прочитатьЗаголовок(данные)
        guard !заголовок.составной else { throw Ошибка.составной }
        return try разобратьПростой(данные, заголовок: заголовок)
    }

    private static func разобратьПростой(_ данные: ArraySlice<UInt8>,
        заголовок: ЗаголовокГлифа,
        наблюдать: (([ПроисхождениеГлифаSFNT.Поле], [Range<Int>]) -> Void)? = nil,
        след: СборщикСледаSFNT? = nil
    ) throws -> [КонтурГлифа] {
        let началоКонтуров = данные.startIndex + заголовок.начало
        let границаКонтуров = данные.startIndex + заголовок.конецКонтуров
        if началоКонтуров == данные.endIndex { return [] }
        let концы = try концыКонтуров(данные[началоКонтуров..<границаКонтуров], диагностика: наблюдать != nil, след: след)
        let инструкции = try сДиагностикой(наблюдать != nil, "инструкции-глифа",
            [границаКонтуров..<min(границаКонтуров + 2, данные.endIndex)]) {
            try диапазонИнструкций(данные[границаКонтуров...], след: след)
        }
        let началоФлагов = инструкции.upperBound
        let количество = (концы.last ?? -1) + 1
        let (флаги, конецФлагов) = try декодироватьФлаги(данные[началоФлагов...], количество: количество, диагностика: наблюдать != nil, след: след)
        let (x, конецX) = try декодироватьКоординаты(данные[конецФлагов...], флаги: флаги, ось: 0, диагностика: наблюдать != nil, след: след)
        let (y, конецY) = try декодироватьКоординаты(данные[конецX...], флаги: флаги, ось: 1, диагностика: наблюдать != nil, след: след)
        наблюдать?([
            .init(имя: "endPtsOfContours", граф: "смещения-глифов", байты: началоКонтуров..<границаКонтуров),
            .init(имя: "instructionLength", граф: "инструкции-глифа", байты: границаКонтуров..<инструкции.lowerBound),
            .init(имя: "flags", граф: "флаги-точек-глифа", байты: началоФлагов..<конецФлагов),
            .init(имя: "xCoordinates", граф: "координаты-глифа", байты: конецФлагов..<конецX),
            .init(имя: "yCoordinates", граф: "координаты-глифа", байты: конецX..<конецY),
        ], [инструкции, конецY..<данные.endIndex].filter { !$0.isEmpty })
        var начало = 0
        return концы.enumerated().map { индекс, конец in
            defer { начало = конец + 1 }
            let точки = (начало...конец).map { i in
                ТочкаГлифа(идентификатор: .init(UInt32(i)), икс: x[i], игрек: y[i], наКривой: флаги[i] & 1 != 0)
            }
            return КонтурГлифа(идентификатор: .init(UInt32(индекс)), точки: точки)
        }
    }
}
