import Foundation

/// Сравнение по точному идентификатору внутри одного графа. Отбор по версии
/// предшествует проверкам формы сигнатуры, компиляции и исполнения.
enum ПланSDK {
    struct Условие: Hashable, Encodable {
        let домен: String
        let введено: String?
        let устарело: String?
        let удалено: String?
        let всегдаУстарело: Bool
        let всегдаНедоступно: Bool
    }

    struct Запись: Hashable, Encodable {
        let путь: [String]
        let вид: String
        let объявление: String
        let условия: [Условие]
        let отбор: String
    }

    struct Изменение: Encodable {
        let ключ: String
        let до: [Запись]?
        let после: [Запись]?
    }

    private static func частоты(_ группа: [Запись]?) -> [Запись: Int] {
        (группа ?? []).reduce(into: [:]) { $0[$1, default: 0] += 1 }
    }

    static func различия(_ до: [String: [Запись]], _ после: [String: [Запись]]) -> [Изменение] {
        Set(до.keys).union(после.keys).sorted().compactMap { ключ in
            частоты(до[ключ]) == частоты(после[ключ]) ? nil : Изменение(ключ: ключ, до: до[ключ], после: после[ключ])
        }
    }

    enum Режим { case первый, сравнить, пробел }

    static func режим(_ до: РеестрSDK.Модуль?, _ после: РеестрSDK.Модуль?) -> Режим {
        func есть(_ м: РеестрSDK.Модуль?) -> Bool {
            guard let м else { return false }
            return ["получен", "дополнительные-графы"].contains(м.статус) && !м.графы.isEmpty
        }
        guard есть(после) else { return .пробел }
        return есть(до) ? .сравнить : .первый
    }

    struct Модуль: Encodable {
        let имя: String
        let было: String
        let стало: String
        var отбор = [String: Int]()
        var первыйСрез = false
        var пересобрать = false
        var сводка = [String: Int]()
        var изменения = [String: [Изменение]]()

        mutating func учесть(_ разница: [Изменение], файл: String, подробно: Bool) {
            guard !разница.isEmpty else { return }
            if подробно { изменения[файл] = разница }
            for запись in разница {
                guard let до = запись.до else { сводка["добавлено", default: 0] += 1; continue }
                guard let после = запись.после else { сводка["удалено", default: 0] += 1; continue }
                сводка["изменено", default: 0] += 1
                if !до.contains(where: { $0.отбор == "deprecated" }),
                   после.contains(where: { $0.отбор == "deprecated" }) {
                    сводка["сталоУстаревшим", default: 0] += 1
                }
            }
        }
    }

    struct Отчёт: Encodable {
        let исходнаяЦель: String
        let новаяЦель: String
        let изменилисьНастройкиSDK: Bool
        var модули = [Модуль]()
        var безСравнения = [String]()
        var затронутыеБиблиотеки: [String]?
        var требуютСверки: [String]?
        var источникиСверки: [String: [String]]?
    }

    static func выбор(_ отчёт: Отчёт) throws -> [String] {
        guard let потребители = отчёт.затронутыеБиблиотеки else { throw Отказ("Нет плана библиотек") }
        let затронуты = Set(отчёт.модули.filter(\.пересобрать).map(\.имя)).union(потребители)
        let известны = Set(отчёт.модули.map(\.имя)).subtracting(отчёт.безСравнения)
        let пробелы = затронуты.subtracting(известны)
        guard пробелы.isEmpty else { throw Отказ("Нет сопоставимых графов: " + пробелы.sorted().joined(separator: ", ")) }
        return затронуты.sorted()
    }

    static func замыкание(_ вход: Set<String>, _ связи: [String: Set<String>]) -> [String] {
        var обратные = [String: Set<String>]()
        for (имя, импорты) in связи {
            for источник in импорты { обратные[источник, default: []].insert(имя) }
        }
        var итог = вход, очередь = Array(вход)
        while let имя = очередь.popLast() {
            for следующий in обратные[имя] ?? [] where итог.insert(следующий).inserted {
                очередь.append(следующий)
            }
        }
        return итог.sorted()
    }

    static func дляИзвлечения(_ имена: [String], _ связи: [String: Set<String>]) throws -> [String] {
        guard !имена.isEmpty, Set(имена).count == имена.count,
              имена.allSatisfy({ $0.wholeMatch(of: /[A-Za-z_][A-Za-z_0-9]*/) != nil })
        else { throw Отказ("Укажите модули по именам без повторов") }
        return замыкание(Set(имена), связи)
    }

    /// Разбираем только заголовок, который пишет Библиотеки.часть.
    /// У точечного импорта имя модуля стоит после вида объявления.
    static func поставщики(_ текст: String) throws -> Set<String> {
        let виды: Set<Substring> = ["typealias", "struct", "class", "enum", "protocol", "let", "var", "func"]
        var итог = Set<String>()
        var остаток = текст[...]
        while !остаток.isEmpty {
            let строка = остаток.prefix { !$0.isNewline }
            остаток = остаток[строка.endIndex...].dropFirst()
            if строка == "extension КаталогAPI {" { return итог }
            var слова = строка.split(whereSeparator: \.isWhitespace)[...]
            if слова.isEmpty || слова.first!.hasPrefix("//") { continue }
            if слова.first == "@preconcurrency" { слова.removeFirst() }
            guard слова.popFirst() == "import", let первое = слова.first else {
                throw Отказ("Неизвестная строка заголовка библиотеки")
            }
            let точечный = виды.contains(первое)
            if точечный { слова.removeFirst() }
            guard слова.count == 1, let путь = слова.first else { throw Отказ("Форма импорта библиотеки") }
            let части = путь.split(separator: ".", omittingEmptySubsequences: false)
            guard let модуль = части.first, !точечный || части.count >= 2,
                  части.allSatisfy({ $0.wholeMatch(of: /[\p{L}_][\p{L}\p{M}\p{N}_]*/) != nil })
            else { throw Отказ("Путь импорта библиотеки") }
            итог.insert(String(модуль))
        }
        throw Отказ("Не найден конец заголовка библиотеки")
    }

    private static func импорты(_ цель: String, _ каталог: URL) throws -> [String: Set<String>] {
        let корень = каталог.resolvingSymlinksInPath()
        let список = корень.appendingPathComponent("цели/" + цель + ".txt")
        let строки = try String(contentsOf: список, encoding: .utf8).split(separator: "\n")
        var связи = [String: Set<String>]()
        for строка in строки where строка != "Основа.swift" && !строка.hasPrefix("цели/") {
            let части = строка.split(separator: "/", omittingEmptySubsequences: false)
            let файл = корень.appendingPathComponent(String(строка))
            guard части.count == 2, !части.contains(".."), !части.contains(""), строка.hasSuffix(".swift"),
                  файл.resolvingSymlinksInPath().path == файл.path else { throw Отказ("Путь библиотеки") }
            let текст = try String(contentsOf: файл, encoding: .utf8)
            guard текст.hasPrefix(меткаПривязок + "\n") else { throw Отказ("Метка библиотеки") }
            let имя = String(части[0])
            связи[имя, default: []].formUnion(try поставщики(текст))
        }
        guard !связи.isEmpty else { throw Отказ("Нет библиотек цели") }
        return связи
    }

    static func потребители(_ отчёт: inout Отчёт, _ каталог: URL) throws {
        let связи = try импорты(отчёт.исходнаяЦель, каталог)
        потребители(&отчёт, связи: связи)
    }

    static func потребители(_ отчёт: inout Отчёт, связи: [String: Set<String>]) {
        let изменены = Set(отчёт.модули.filter(\.пересобрать).map(\.имя))
        let сверены = Set(отчёт.модули.map(\.имя)).subtracting(отчёт.безСравнения)
        var причины = [String: [String]]()
        for имя in связи.keys.sorted() {
            for источник in связи[имя, default: []].union([имя]).subtracting(сверены) {
                причины[источник, default: []].append(имя)
            }
        }
        отчёт.источникиСверки = причины
        отчёт.затронутыеБиблиотеки = замыкание(изменены, связи).filter { связи[$0] != nil }
        отчёт.требуютСверки = замыкание(Set(причины.keys), связи).filter { связи[$0] != nil }
    }

    /// Для явной пересборки расширяем набор до извлечения. Это позволяет
    /// получить свежие графы всех известных потребителей за один проход.
    static func пересобрать(_ пути: [String]) throws {
        guard пути.count >= 8 else {
            throw Отказ("Укажите SDK, цель, прежние графы, новые графы, библиотеки, новый каталог SIL и имена модулей")
        }
        let sdk = пути[1], цель = пути[2], прежние = пути[3], новые = пути[4], отчёты = пути[6]
        let библиотеки = URL(fileURLWithPath: пути[5])
        let база = try Вход(прежние)
        guard try ПлатформаApple(цель).sdk == база.версия.sdk,
              цель.split(separator: "-").first == база.реестр.цель.split(separator: "-").first
        else { throw Отказ("Сменились платформа, среда или архитектура") }
        let папки = [новые, отчёты].map { URL(fileURLWithPath: $0).standardizedFileURL }
        guard !папки[0].pathComponents.starts(with: папки[1].pathComponents),
              !папки[1].pathComponents.starts(with: папки[0].pathComponents)
        else { throw Отказ("Графам и отчётам нужны отдельные каталоги") }
        for папка in папки {
            let родитель = папка.deletingLastPathComponent()
            guard родитель.path == родитель.resolvingSymlinksInPath().path,
                  try !FileManager.default.contentsOfDirectory(atPath: родитель.path).contains(папка.lastPathComponent),
                  !FileManager.default.fileExists(atPath: папка.path)
            else { throw Отказ("Нужен новый каталог " + папка.lastPathComponent) }
        }
        try ПубличныеИмпортыSDK.сверить(URL(fileURLWithPath: sdk))
        let связи = try импорты(база.реестр.цель, библиотеки)
        let выбор = try дляИзвлечения(Array(пути.dropFirst(7)), связи)
        try РеестрSDK.выполнить(["--модули-sdk", sdk, цель, новые] + выбор)
        let план = try сравнить(прежние, новые, выбор, подробно: false)
        try FileHandle.standardError.write(contentsOf: документJSON(план))
        guard план.безСравнения.isEmpty else { throw Отказ("Не получены все выбранные графы") }
        try проверить(sdk, новые, отчёты, пути[5], база.реестр.цель, выбор)
    }

    static func проверить(_ sdk: String, _ графы: String, _ отчёты: String, _ библиотеки: String,
                          _ цель: String, _ выбор: [String]) throws {
        // В существующей команде пустой список означает проверку всего SDK.
        guard !выбор.isEmpty else { return }
        try ПроверкаSDK.выполнить(["--проверить-sdk", sdk, графы, отчёты] + выбор)
        let итог = try ПроверкаSDK.сверитьСборку(графы, отчёты, библиотеки, цель, выбор)
        try FileHandle.standardError.write(contentsOf: документJSON(итог))
    }

    private struct Вход {
        let каталог: URL
        let реестр: РеестрSDK
        let версия: ПлатформаApple
        var модули = [String: РеестрSDK.Модуль]()

        init(_ путь: String) throws {
            каталог = URL(fileURLWithPath: путь, isDirectory: true).resolvingSymlinksInPath()
            реестр = try JSONDecoder().decode(РеестрSDK.self, from: Data(contentsOf: каталог.appendingPathComponent("реестр.json")))
            версия = try ПлатформаApple(реестр.цель)
            for м in реестр.модули {
                guard !м.имя.isEmpty, модули.updateValue(м, forKey: м.имя) == nil
                else { throw Отказ("Пустое или повторное имя в реестре") }
            }
        }

        func данные(_ м: РеестрSDK.Модуль, _ имя: String) throws -> Data? {
            guard м.графы[имя] != nil else { return nil }
            let папка = м.каталог ?? м.имя
            let файл = каталог.appendingPathComponent(папка).appendingPathComponent(имя)
            guard !папка.isEmpty, ![".", ".."].contains(папка), !папка.contains("/"),
                  !имя.contains("/"), имя.hasSuffix(".symbols.json"),
                  файл.resolvingSymlinksInPath().path == файл.path,
                  try файл.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
            else { throw Отказ("Неверный путь графа " + имя) }
            return try Data(contentsOf: файл, options: .mappedIfSafe)
        }
    }

    static func сравнить(_ старый: String, _ новый: String, _ имена: [String], подробно: Bool = true) throws -> Отчёт {
        let а = try Вход(старый), б = try Вход(новый)
        let первая = а.реестр.цель, вторая = б.реестр.цель
        guard а.версия.sdk == б.версия.sdk, первая.split(separator: "-").first == вторая.split(separator: "-").first
        else { throw Отказ("Сравнивайте одну архитектуру, систему и среду исполнения") }
        let все = Set(а.модули.keys).union(б.модули.keys)
        guard !все.isEmpty, Set(имена).isSubset(of: все), Set(имена).count == имена.count
        else { throw Отказ("Проверьте выбор модулей") }
        let смена = а.реестр.версия != б.реестр.версия
        var отчёт = Отчёт(исходнаяЦель: первая, новаяЦель: вторая, изменилисьНастройкиSDK: смена)
        for имя in (имена.isEmpty ? Array(все) : имена).sorted() {
            var модуль = Модуль(имя: имя, было: а.модули[имя]?.статус ?? "нет в реестре",
                               стало: б.модули[имя]?.статус ?? "нет в реестре")
            let действие = режим(а.модули[имя], б.модули[имя])
            guard действие != .пробел, let после = б.модули[имя] else {
                отчёт.безСравнения.append(имя)
                отчёт.модули.append(модуль)
                continue
            }
            модуль.первыйСрез = действие == .первый
            let пустой = РеестрSDK.Модуль(имя: имя, источники: [])
            let до = модуль.первыйСрез ? пустой : (а.модули[имя] ?? пустой)
            модуль.пересобрать = модуль.первыйСрез || смена || первая != вторая ||
                до.статус != после.статус || до.источники.sorted() != после.источники.sorted()
            for файл in Set(до.графы.keys).union(после.графы.keys).sorted() {
                let старые = try а.данные(до, файл)
                let новые = а.каталог == б.каталог ? старые : try б.данные(после, файл)
                let было = try старые.map { try срезОбъявлений($0, а.версия, до.графы[файл]!) } ?? [:]
                let повтор = старые == новые && первая == вторая && до.графы[файл] == после.графы[файл]
                let стало = повтор ? было : try новые.map { try срезОбъявлений($0, б.версия, после.графы[файл]!) } ?? [:]
                for группа in стало.values {
                    for запись in группа { модуль.отбор[запись.отбор, default: 0] += 1 }
                }
                if !повтор {
                    модуль.пересобрать = true
                    // При первом наблюдении нет основания считать каждое API новым.
                    if модуль.первыйСрез { continue }
                    модуль.учесть(различия(было, стало), файл: файл, подробно: подробно)
                }
            }
            отчёт.модули.append(модуль)
        }
        return отчёт
    }
}
