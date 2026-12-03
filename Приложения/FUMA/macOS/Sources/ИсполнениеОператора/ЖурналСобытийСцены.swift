#if FUMA_MACOS
import КонтейнерНаблюдений
import CryptoKit
import Foundation

struct ОтветШагаСцены: Codable {
    let результат: String?
    let байтов: Int
    let хэш: String?

    init(_ ответ: String) {
        байтов = ответ.utf8.count
        if байтов <= 65_536 {
            результат = ответ
            хэш = nil
        } else {
            результат = nil
            хэш = SHA256.hash(data: Data(ответ.utf8)).map { String(format: "%02x", $0) }.joined()
        }
    }
}

extension ОтветШагаСцены {
    func совпадает(_ ответ: String) -> Bool {
        guard байтов == ответ.utf8.count else { return false }
        if let результат { return результат.utf8.elementsEqual(ответ.utf8) }
        guard let хэш else { return false }
        return ОтветШагаСцены(ответ).хэш == хэш
    }
}

/// Сохраняет вход до вызовов каталога. Чтение восстанавливает наблюдение без вызова каталога.
@MainActor public final class ЖурналСобытийСцены {
    private static let типВхода = "fum.вход-сцены"
    private static let типИсхода = "fum.исход-сцены"
    private static let типРедакции = "fum.редакция-обработчика-сцены"
    private static let типПостроения = "fum.построение-сцены"
    private static let этапПостроения = "построение"
    private static let этапРедакции = "редакция"
    private static let профиль = "fum.программа-события-сцены.1"
    private let сегмент: Сегмент
    private var отказ = false
    private var последниеРедакции: [String: String] = [:]

    enum Ошибка: Error {
        case записьНедоступна
        case неизвестноеСобытие
        case неизвестнаяРедакция
    }

    struct ПривязкаОбработчика: Codable {
        let источник: СеансFUMA.ИсточникДействия
        let программа: [ШагСобытияFUMA]
    }

    private struct РедакцияОбработчика: Codable {
        let версия: String
        let элемент: String
        let предыдущая: String?
        let восстановленаИз: String?
        let привязка: ПривязкаОбработчика?
    }

    private struct СписокПостроений: Encodable {
        let схема = "fum.список-построений-сцены.1"
        let неполныйХвост: Bool
        let версии: [String]
    }

    private struct СводкаРедакции: Encodable {
        let версия: String
        let предыдущая: String?
        let восстановленаИз: String?
        let привязана: Bool
    }

    private struct ИсторияОбработчика: Encodable {
        let схема = "fum.история-обработчика-сцены.1"
        let элемент: String
        let неполныйХвост: Bool
        let редакции: [СводкаРедакции]
    }

    struct Вход: Codable {
        let событие: String
        let элемент: String
        let источник: String
        let окно: Int?
        let поля: [String: String]
        let программа: [ШагСобытияFUMA]
        var кадр: МестоКадра?
        var редакцияОбработчика: String?
    }

    struct Исход: Codable {
        let событие: String
        let ответы: [ОтветШагаСцены]
        let ошибка: String?
        var кадр: СнимокКадраСцены.Данные?
    }

    private struct Сводка: Encodable {
        let событие: String
        let время: String
        let завершено: Bool
    }

    private struct Перечень: Encodable {
        let схема = "fum.перечень-событий-сцены.1"
        let неполныйХвост: Bool
        let события: [Сводка]
    }

    struct Наблюдение: Encodable {
        let схема = "fum.наблюдение-сцены.1"
        let неполныйХвост: Bool
        let состояние: String
        let вход: Вход
        let исход: Исход?
    }

    @MainActor static func аргументы(_ наблюдение: Наблюдение, номер: Int) throws -> [String: String] {
        let вход = наблюдение.вход
        guard вход.программа.indices.contains(номер), let исход = наблюдение.исход
        else { throw ПамятьAPI.Отказ.аргументы }
        return try вход.программа[номер].аргументы.mapValues { текст in
            let аргумент = try ПрограммаСобытияFUMA.Аргумент(
                текст, предыдущих: номер, поля: Set(вход.поля.keys))
            return try аргумент.подставить(поля: вход.поля) { индекс in
                guard исход.ответы.indices.contains(индекс), let ответ = исход.ответы[индекс].результат
                else { throw ПамятьAPI.Отказ.аргументы }
                return ответ
            }
        }
    }

    public init(каталог: URL) throws {
        сегмент = try Сегмент(кореньДанных: каталог, запись: true)
        guard !сегмент.естьХвост else { throw ОшибкаКонтейнера.неполныйХвост }
        try Self.прочитатьРедакции(сегмент) { редакция in
            последниеРедакции[редакция.элемент] = редакция.версия
        }
    }

    func сохранитьРедакциюОбработчика(элемент: String, привязка: ПривязкаОбработчика?,
                                      восстановленаИз версияИсточника: UUID? = nil) throws -> String {
        let версия = UUID().uuidString.lowercased()
        let редакция = РедакцияОбработчика(версия: версия, элемент: элемент,
            предыдущая: последниеРедакции[элемент], восстановленаИз: версияИсточника?.uuidString.lowercased(),
            привязка: привязка)
        try сохранить(версия, тип: Self.типРедакции, этап: Self.этапРедакции, данные: редакция)
        последниеРедакции[элемент] = версия
        return версия
    }

    func найтиОбработчик(элемент: String, версия: UUID) throws -> ПривязкаОбработчика? {
        try найтиОбработчики([элемент: версия])[элемент]
    }

    func найтиОбработчики(_ выбор: [String: UUID]) throws -> [String: ПривязкаОбработчика] {
        guard !отказ else { throw Ошибка.записьНедоступна }
        guard !выбор.isEmpty else { return [:] }
        let искомые = выбор.mapValues { $0.uuidString.lowercased() }
        var найденные: [String: ПривязкаОбработчика] = [:]
        try Self.прочитатьРедакции(сегмент) { редакция in
            if искомые[редакция.элемент] == редакция.версия {
                найденные[редакция.элемент] = редакция.привязка
            }
        }
        return найденные
    }

    func сохранитьПостроение(_ снимок: СнимокПостроенияСцены) throws {
        try сохранить(снимок.версия, тип: Self.типПостроения, этап: Self.этапПостроения, данные: снимок)
    }

    func найтиПостроение(_ версия: UUID) throws -> СнимокПостроенияСцены {
        guard !отказ else { throw Ошибка.записьНедоступна }
        return try Self.построение(сегмент, версия: версия)
    }

    private static func построение(_ читатель: Сегмент, версия: UUID) throws -> СнимокПостроенияСцены {
        let uuid = версия.uuidString.lowercased()
        let идентификатор = uuid + ":" + этапПостроения
        guard читатель.записи.contains(where: { версияПостроения($0.описание) == uuid })
        else { throw ПостроениеСцены.Отказ.нетСнимка }
        let снимок = try JSONDecoder().decode(СнимокПостроенияСцены.self, from: читатель.извлечь(идентификатор))
        guard снимок.версия == uuid else { throw ОшибкаКонтейнера.повреждение }
        return снимок
    }

    private static func версияПостроения(_ описание: ОписаниеНаблюдения) -> String? {
        let суффикс = ":" + этапПостроения
        guard описание.тип == типПостроения, описание.версияСхемы == 1,
              описание.спецификация == Data(профиль.utf8),
              описание.идентификатор.hasSuffix(суффикс) else { return nil }
        let версия = String(описание.идентификатор.dropLast(суффикс.count))
        guard UUID(uuidString: версия)?.uuidString.lowercased() == версия else { return nil }
        return версия
    }

    public static func снимокПостроения(каталог: URL, версия: UUID? = nil) throws -> Data {
        let читатель = try Сегмент(кореньДанных: каталог, запись: false)
        defer { читатель.закрыть() }
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        if let версия { return try кодировщик.encode(построение(читатель, версия: версия)) }
        let версии = читатель.записи.compactMap { версияПостроения($0.описание) }
        return try кодировщик.encode(СписокПостроений(неполныйХвост: читатель.естьХвост, версии: версии))
    }

    func начать(элемент: String, источник: String, окно: Int?,
                поля: [String: String], программа: [ШагСобытияFUMA], кадр: МестоКадра? = nil,
                редакцияОбработчика: String? = nil) throws -> Вход {
        guard !отказ, сегмент.записи.count <= Пределы.записи - 2 else { throw Ошибка.записьНедоступна }
        let uuid = UUID().uuidString.lowercased()
        let вход = Вход(событие: uuid, элемент: элемент, источник: источник, окно: окно,
                        поля: поля, программа: программа, кадр: кадр, редакцияОбработчика: редакцияОбработчика)
        try сохранить(uuid, тип: Self.типВхода, этап: "вход", данные: вход)
        return вход
    }

    func завершить(_ вход: Вход, ответы: [ОтветШагаСцены], ошибка: String?) throws -> Наблюдение {
        var исход = Исход(событие: вход.событие, ответы: ответы, ошибка: ошибка)
        let состояние = ошибка == nil ? "выполнено" : "отказ"
        if let место = вход.кадр, место.выбранная == nil, ошибка == nil {
            let запись = Наблюдение(неполныйХвост: false, состояние: состояние, вход: вход, исход: исход)
            исход.кадр = try? СнимокКадраСцены.извлечь(запись, каталог: .общий)
        }
        try сохранить(вход.событие, тип: Self.типИсхода, этап: "исход", данные: исход)
        return Наблюдение(неполныйХвост: false, состояние: состояние, вход: вход, исход: исход)
    }

    private func сохранить<T: Encodable>(_ uuid: String, тип: String, этап: String, данные: T) throws {
        guard !отказ else { throw Ошибка.записьНедоступна }
        do {
            let описание = ОписаниеНаблюдения(идентификатор: uuid + ":" + этап, тип: тип,
                источник: "fum-mcp/scene", время: ISO8601DateFormatter().string(from: Date()),
                спецификация: Data(Self.профиль.utf8))
            let кодировщик = JSONEncoder()
            кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
            _ = try сегмент.добавить(описание, данные: кодировщик.encode(данные))
        } catch {
            отказ = true
            throw error
        }
    }

    private struct Индекс {
        let входы: [ОписаниеНаблюдения]
        let исходы: Set<String>

        @MainActor init(_ читатель: Сегмент) {
            let описания = читатель.записи.map(\.описание).filter {
                $0.версияСхемы == 1 && $0.спецификация == Data(профиль.utf8)
            }
            исходы = Set(описания.filter { $0.тип == типИсхода }.map(\.идентификатор))
            входы = описания.filter { $0.тип == типВхода && $0.идентификатор.hasSuffix(":вход") }
        }
    }

    private static func прочитатьРедакции(_ читатель: Сегмент,
                                          обработать: (РедакцияОбработчика) -> Void) throws {
        let декодировщик = JSONDecoder()
        var последние: [String: String] = [:]
        var сохранённыеПривязки: [String: String] = [:]
        for запись in читатель.записи {
            let описание = запись.описание
            guard описание.тип == типРедакции, описание.версияСхемы == 1,
                  описание.спецификация == Data(профиль.utf8) else { continue }
            let редакция = try декодировщик.decode(РедакцияОбработчика.self, from: читатель.извлечь(описание.идентификатор))
            guard UUID(uuidString: редакция.версия)?.uuidString.lowercased() == редакция.версия,
                  описание.идентификатор == редакция.версия + ":" + этапРедакции,
                  !редакция.элемент.isEmpty, редакция.элемент.utf8.count <= 128,
                  последние[редакция.элемент] == редакция.предыдущая else { throw ОшибкаКонтейнера.повреждение }
            if let источник = редакция.восстановленаИз {
                guard редакция.привязка != nil, сохранённыеПривязки[источник] == редакция.элемент
                else { throw ОшибкаКонтейнера.повреждение }
            }
            if редакция.привязка != nil { сохранённыеПривязки[редакция.версия] = редакция.элемент }
            обработать(редакция)
            последние[редакция.элемент] = редакция.версия
        }
    }

    public static func историяОбработчика(каталог: URL, элемент: String, версия: UUID?) throws -> Data {
        let читатель = try Сегмент(кореньДанных: каталог, запись: false)
        defer { читатель.закрыть() }
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        let искомая = версия?.uuidString.lowercased()
        var выбранная: РедакцияОбработчика?
        var сводки: [СводкаРедакции] = []
        try прочитатьРедакции(читатель) { редакция in
            guard редакция.элемент == элемент else { return }
            if искомая == nil {
                сводки.append(СводкаРедакции(версия: редакция.версия, предыдущая: редакция.предыдущая,
                    восстановленаИз: редакция.восстановленаИз, привязана: редакция.привязка != nil))
            } else if редакция.версия == искомая {
                выбранная = редакция
            }
        }
        if искомая != nil {
            guard let выбранная else { throw Ошибка.неизвестнаяРедакция }
            return try кодировщик.encode(выбранная)
        }
        return try кодировщик.encode(ИсторияОбработчика(элемент: элемент,
            неполныйХвост: читатель.естьХвост, редакции: сводки))
    }

    public static func копияИстории(из каталог: URL, в цель: URL) throws -> Data {
        let читатель = try Сегмент(кореньДанных: каталог, запись: false)
        defer { читатель.закрыть() }
        let квитанция = try читатель.скопироватьПодтверждённое(в: цель)
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        return try кодировщик.encode(квитанция)
    }

    public static func прочитать(каталог: URL, событие: UUID? = nil) throws -> Data {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        if let событие {
            return try кодировщик.encode(наблюдение(каталог: каталог, событие: событие))
        }
        let читатель = try Сегмент(кореньДанных: каталог, запись: false)
        defer { читатель.закрыть() }
        let индекс = Индекс(читатель)
        let список = индекс.входы.map { запись in
            let uuid = String(запись.идентификатор.dropLast(":вход".count))
            return Сводка(событие: uuid, время: запись.время, завершено: индекс.исходы.contains(uuid + ":исход"))
        }
        return try кодировщик.encode(Перечень(неполныйХвост: читатель.естьХвост, события: список))
    }

    static func наблюдение(каталог: URL, событие: UUID) throws -> Наблюдение {
        let читатель = try Сегмент(кореньДанных: каталог, запись: false)
        defer { читатель.закрыть() }
        let индекс = Индекс(читатель)
        let uuid = событие.uuidString.lowercased()
        guard индекс.входы.contains(where: { $0.идентификатор == uuid + ":вход" })
        else { throw Ошибка.неизвестноеСобытие }
        let вход = try входИзСегмента(читатель, uuid: uuid)
        return try наблюдениеИзСегмента(читатель, индекс: индекс, вход: вход)
    }

    private static func входИзСегмента(_ читатель: Сегмент, uuid: String) throws -> Вход {
        let вход = try JSONDecoder().decode(Вход.self, from: читатель.извлечь(uuid + ":вход"))
        guard вход.событие == uuid else { throw ОшибкаКонтейнера.повреждение }
        return вход
    }

    private static func наблюдениеИзСегмента(_ читатель: Сегмент, индекс: Индекс, вход: Вход) throws -> Наблюдение {
        let uuid = вход.событие
        let декодировщик = JSONDecoder()
        let исход: Исход?
        if индекс.исходы.contains(uuid + ":исход") {
            let запись = try декодировщик.decode(Исход.self, from: читатель.извлечь(uuid + ":исход"))
            guard запись.событие == uuid, запись.ответы.count <= вход.программа.count,
                  запись.ошибка != nil || запись.ответы.count == вход.программа.count
            else { throw ОшибкаКонтейнера.повреждение }
            исход = запись
        } else {
            исход = nil
        }
        let состояние = исход.map { $0.ошибка == nil ? "выполнено" : "отказ" } ?? "исход-неизвестен"
        return Наблюдение(неполныйХвост: читатель.естьХвост, состояние: состояние, вход: вход, исход: исход)
    }

    public static func версииКадров(каталог: URL, серия: UUID) throws -> Data {
        let читатель = try Сегмент(кореньДанных: каталог, запись: false)
        defer { читатель.закрыть() }
        let индекс = Индекс(читатель)
        var кадры = ВерсииКадраСцены(серия: серия.uuidString.lowercased())
        for описание in индекс.входы {
            let uuid = String(описание.идентификатор.dropLast(":вход".count))
            let вход = try входИзСегмента(читатель, uuid: uuid)
            guard вход.кадр?.серия == кадры.серия else { continue }
            let запись = try наблюдениеИзСегмента(читатель, индекс: индекс, вход: вход)
            try кадры.применить(запись)
        }
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]
        return try кодировщик.encode(кадры.статус(неполныйХвост: читатель.естьХвост))
    }
}
#endif
