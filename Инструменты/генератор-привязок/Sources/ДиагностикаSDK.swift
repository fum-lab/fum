import Foundation

/// Один окончательный исход на ключ. Признак служит для отбора, не меняет допуск.
struct ДиагностикаSDK {
    struct Группа: Encodable {
        let статус: String
        let признак: String
        let число: Int
        let поМодулям: [String: Int]
        let пример: String
    }

    struct Итог: Encodable {
        let схема = 1
        let цель: String
        let отпечаток: String
        let модулей: Int
        let проверено: Int
        let коллизия: Int
        let отклонено: Int
        let неизвестно: Int
        let группы: [Группа]
    }

    static let файл = "диагностика.json"

    static func признак(_ текст: String) -> String {
        if текст.hasPrefix(ПроверкаSDK.меткаЛитерала) { return "точность-литерала" }
        if текст.hasPrefix("parameter of noncopyable type '"), текст.hasSuffix("' must specify ownership") {
            return "владение"
        }
        if текст.contains(" requires that '") {
            for тип in ["Copyable", "Escapable"] where текст.hasSuffix("' conform to '\(тип)'") { return тип }
        }
        if текст == "a function cannot return a ~Escapable result" { return "возврат" }
        if текст.hasSuffix("[#RegionIsolation::SendingRisksDataRace]") { return "изоляция" }
        return "прочее"
    }

    private struct Причина: Hashable {
        let статус: String
        let признак: String
    }
    private let цель: String
    private var отпечатки: Data
    private var модули = Set<String>()
    private var принято = 0
    private var выборки = [Причина: [String]]()

    init(цель: String, реестр: Data) {
        self.цель = цель
        отпечатки = Data(ТочкаSIL.хэш(реестр).utf8)
    }

    private static func модуль(_ ключ: String) -> String { String(ключ.prefix { $0 != "." }) }

    mutating func добавить(_ исходы: [String: ПроверкаSDK.Исход], данные: Data) throws {
        guard let первый = исходы.keys.first else { throw Отказ("Пустой отчёт модуля") }
        let имя = Self.модуль(первый)
        guard !имя.isEmpty, !модули.contains(имя) else { throw Отказ("Пустое или повторное имя модуля") }
        var отбор = [Причина: [String]]()
        var успешные = 0
        for (ключ, исход) in исходы {
            guard ключ.hasPrefix(имя + "."), ключ != имя + "." else { throw Отказ("Смешаны модули или пуст ключ") }
            switch исход.статус {
            case "проверено" where исход.причина == nil:
                успешные += 1
            case "отклонено", "неизвестно", "коллизия":
                guard let текст = исход.причина, !текст.isEmpty else { throw Отказ("Нет причины исхода") }
                let причина = Причина(статус: исход.статус, признак: Self.признак(текст))
                отбор[причина, default: []].append(ключ)
            default: throw Отказ("Противоречивый или неизвестный исход")
            }
        }
        модули.insert(имя)
        отпечатки.append(contentsOf: ТочкаSIL.хэш(данные).utf8)
        принято += успешные
        for (причина, ключи) in отбор { выборки[причина, default: []].append(contentsOf: ключи) }
    }

    var итог: Итог {
        let группы = выборки.map { причина, ключи in
            Группа(статус: причина.статус, признак: причина.признак, число: ключи.count,
                   поМодулям: Dictionary(grouping: ключи, by: Self.модуль).mapValues(\.count),
                   пример: ключи.min()!)
        }.sorted {
            if $0.число != $1.число { return $0.число > $1.число }
            return ($0.статус, $0.признак) < ($1.статус, $1.признак)
        }
        func число(_ статус: String) -> Int { группы.filter { $0.статус == статус }.reduce(0) { $0 + $1.число } }
        return Итог(цель: цель, отпечаток: ТочкаSIL.хэш(отпечатки), модулей: модули.count,
                    проверено: принято, коллизия: число("коллизия"), отклонено: число("отклонено"), неизвестно: число("неизвестно"), группы: группы)
    }

    func ключи(_ статус: String, _ признак: String) throws -> [String] {
        guard let список = выборки[Причина(статус: статус, признак: признак)] else {
            throw Отказ("Такой группы нет в диагностике SDK")
        }
        return список.sorted()
    }

    /// Старые проверки тоже читаются. Без сохранённого итога нельзя заметить потерю последнего модуля.
    static func прочитать(_ папка: URL, стадия: String, реестрДляПовтора: Data? = nil) throws -> Self {
        try разобрать(FileManager.default.contentsOfDirectory(atPath: папка.path), стадия: стадия,
                      реестрДляПовтора: реестрДляПовтора) {
            try Data(contentsOf: папка.appendingPathComponent($0))
        }
    }

    static func разобрать(_ список: [String], стадия: String, реестрДляПовтора: Data?,
                          данные: (String) throws -> Data) throws -> Self {
        struct ЕстьПлан: Decodable {}
        struct Запись: Decodable { let исход: ПроверкаSDK.Исход; let специализация: ЕстьПлан? }
        struct Квитанция: Decodable { let отчёт: String; let контекст: String }
        guard try данные("стадия.txt") == Data((стадия + "\n").utf8) else { throw Отказ("Нет завершённой стадии SIL") }
        let отчёты = список.filter { $0.hasPrefix("модуль-") && $0.hasSuffix(".json") }
        let квитанции = список.filter { $0.hasPrefix("модуль-") && $0.hasSuffix(".json.sil") }
        guard квитанции.count == отчёты.count else { throw Отказ("Неполный набор квитанций SIL") }
        let реестр = try данные("реестр.json")
        if let ожидаемый = реестрДляПовтора, ожидаемый != реестр { throw Отказ("Разные реестры SDK") }
        let декодер = JSONDecoder()
        let цель = try декодер.decode(РеестрSDK.self, from: реестр).цель
        var итог = Self(цель: цель, реестр: реестр)
        var контекст: String?
        for номер in отчёты.indices {
            let имя = "модуль-\(номер).json"
            let байты = try данные(имя)
            let чек = try декодер.decode(Квитанция.self, from: данные(имя + ".sil"))
            guard чек.отчёт == ТочкаSIL.хэш(байты), !чек.контекст.isEmpty,
                  контекст == nil || чек.контекст == контекст else { throw Отказ("Не совпала квитанция " + имя) }
            контекст = чек.контекст
            let записи = try декодер.decode([String: Запись].self, from: байты)
            if реестрДляПовтора != nil && записи.values.contains(where: { $0.специализация != nil }) {
                throw Отказ("Для специализаций нужен исходный план")
            }
            try итог.добавить(записи.mapValues(\.исход), данные: байты)
        }
        if список.contains(файл) {
            guard try данные(файл) == документJSON(итог.итог) else { throw Отказ("Изменился состав или итог диагностики SDK") }
        } else {
            guard !отчёты.isEmpty else { throw Отказ("Нет отчётов SIL") }
            try FileHandle.standardError.write(contentsOf: Data("Нет сохранённой сводки. Учтены только найденные отчёты.\n".utf8))
        }
        return итог
    }
}
