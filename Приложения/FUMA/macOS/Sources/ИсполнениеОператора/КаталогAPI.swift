import Foundation
#if canImport(CryptoKit)
import CryptoKit
#endif

struct КаталогAPI: Sendable {
    typealias Отказ = ПамятьAPI.Отказ

    private struct Запись: Encodable, Sendable {
        let операция: String
        let короткоеИмя: String?
        let возвращает: String
        let требуетСохранения: Bool?
        let ссылки: [Int]?
        let главныйАктор: Bool?
        let начинаяСMacOS: String?
    }

    private struct Страница: Encodable {
        let всего: Int
        let функции: [Запись]
        let далее: Int?
    }

    static let общий = КаталогAPI()
    private var записи: [Запись] = []
    private var полныеИмена: [String: String] = [:]

    private mutating func сократить(_ имя: String) -> String? {
        #if canImport(CryptoKit)
        guard имя.utf8.count >= 1024 else { return nil }
        let хеш = SHA256.hash(data: Data(имя.utf8))
        let ключ = "sha256:" + хеш.map { String(format: "%02x", $0) }.joined()
        // Не направляем неоднозначное сокращение ни к одному из вызовов.
        if let прежнее = полныеИмена[ключ], !прежнее.utf8.elementsEqual(имя.utf8) {
            полныеИмена[ключ] = ""
            return nil
        }
        полныеИмена[ключ] = имя
        return ключ
        #else
        return nil
        #endif
    }

    private func полноеИмя(_ ключ: String) throws -> String {
        guard ключ.hasPrefix("sha256:") else { return ключ }
        guard let имя = полныеИмена[ключ], !имя.isEmpty else { throw Отказ.имя }
        return имя
    }
    private var инструкции: [String: (модули: [String], код: String)] = [:]
    private var ожидания = Set<String>()
    private var версияОбщихМодулей: String?
    private var функции: [String: @MainActor @Sendable (inout ПамятьAPI, [String: String]) async throws -> String] = [:]

    private init() {
        заполнить()
        // Именованный аргумент и строковый результат первого протокола FUMA.
        let имя = "тип-содержимого"
        инструкции[имя] = (["Foundation"], "    try обработать(\"\(имя)\", определитьТипСодержимого)")
        функции[имя] = { _, аргументы in try определитьТипСодержимого(аргументы) }
        #if FUMA_MACOS || FUMA_CTLINE
        подключитьБиблиотеки()
        #endif
        #if FUMA_MACOS || FUMA_LINUX
        подключитьФайлы()
        #endif
        #if FUMA_MACOS || FUMA_LINUX || FUMA_DATA
        подключитьBase64()
        подключитьКодировкиСтрок()
        #endif
        #if FUMA_LINUX
        подключитьLinux()
        #endif
        #if FUMA_MACOS || FUMA_TEXT || FUMA_SELECTION
        подключитьДиапазоныТекста()
        #endif
        #if FUMA_MACOS || FUMA_SELECTION
        подключитьВыделение()
        #if FUMA_UIKIT_SELECTION
        подключитьВыделениеUIKit()
        #endif
        #endif
        #if FUMA_MACOS || FUMA_EDITS
        подключитьПравки()
        #endif
        #if FUMA_MACOS || FUMA_SEQUENCE
        подключитьПоследовательности()
        #endif
        #if FUMA_MACOS || FUMA_LINUX || FUMA_TUPLES
        модуль10001()
        #endif
        #if FUMA_PORTABLE && !FUMA_MACOS
        подключитьСловариFoundation()
        подключитьМножестваFoundation()
        #endif
        #if FUMA_MACOS
        подключитьОкно()
        подключитьБраузер()
        подключитьРастрMetal()
        #if compiler(>=6.4) && canImport(AccessoryAccess)
        if #available(macOS 27.3, *) {
            версияОбщихМодулей = "27.3"
            модуль513(); модуль514()
            версияОбщихМодулей = nil
            подключитьВыпускSDK()
            #if arch(arm64)
            версияОбщихМодулей = "27.3"
            подключитьОбщиеМодули()
            подключитьСловариFoundation()
            подключитьМножестваFoundation()
            подключитьКодыMetal()
            подключитьКодыCoreGraphics()
            подключитьКодыCoreText()
            подключитьКодыImageIO()
            подключитьКодыQuartzCore()
            подключитьКодыModelIO()
            подключитьКодыSpriteKit()
            версияОбщихМодулей = nil
            #endif
            модуль792(); модуль793(); модуль794(); модуль795(); модуль796()
        } else { основаVZ() }
        #else
        основаVZ()
        #endif
        #endif
    }

    private static func проверитьРесурс<T>(_ значение: T) throws -> T {
        guard let имя = значение as? String, !имя.isEmpty, !имя.utf8.contains(0),
              Bundle.main.url(forResource: имя, withExtension: nil) != nil
        else { throw NSError(domain: "FUMA.Bundle", code: 1) }
        return значение
    }

    mutating func добавить<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) throws -> Выход, импорт: String? = nil, зависимости: [String] = [],
        начинаяСMacOS: String? = nil
    ) {
        // Foundation принудительно извлекает URL. Проверяем уже декодированное имя,
        // включая ссылки на ячейки. Комплект программы должен оставаться неизменным.
        if имя == "Foundation.URL.init(fileReferenceLiteralResourceName:String)" {
            let код = #"{ name in guard !name.isEmpty, !name.utf8.contains(0), Bundle.main.url(forResource: name, withExtension: nil) != nil else { throw NSError(domain: "FUMA.Bundle", code: 1) }; return (\#(выражение))(name) } as @Sendable (String) throws -> URL"#
            let проверенная: @Sendable (repeat each Вход) throws -> Выход = { (значения: repeat each Вход) in
                try функция(repeat Self.проверитьРесурс(each значения))
            }
            добавить(имя, тип, код, проверенная, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS)
            return
        }
        добавить(имя, тип, выражение, функция, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS)
    }

    mutating func добавить<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) throws -> Выход, импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool,
        начинаяСMacOS: String? = nil
    ) {
        var ссылки: [Int] = []
        var номер = 0
        for типВхода in repeat (each Вход).self {
            номер += 1
            if !(типВхода is any Decodable.Type) { ссылки.append(номер) }
        }
        зарегистрировать(имя, тип, выражение, выход: Выход.self, ссылки: ссылки,
                          импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS)
        функции[имя] = { память, аргументы in try память.вызвать(аргументы, функция, операция: имя) }
    }

    mutating func добавитьОжидание<each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (repeat each Вход) async throws -> Выход, импорт: String? = nil, зависимости: [String] = [],
        начинаяСMacOS: String? = nil
    ) {
        добавитьОжидание(имя, тип, выражение, функция, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS)
    }

    mutating func добавитьОжидание<each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) async throws -> Выход, импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool,
        начинаяСMacOS: String? = nil
    ) {
        var ссылки: [Int] = []
        var номер = 0
        for типВхода in repeat (each Вход).self {
            номер += 1
            if !(типВхода is any Decodable.Type) { ссылки.append(номер) }
        }
        зарегистрировать(имя, тип, выражение, ожидает: true, выход: Выход.self, ссылки: ссылки,
                          импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS)
        функции[имя] = { память, аргументы in try await память.ожидать(аргументы, функция, операция: имя) }
    }

    mutating func добавитьИзменение<Первый: Sendable, each Вход: Sendable, Выход: Sendable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @Sendable (inout Первый, repeat each Вход) throws -> Выход, импорт: String? = nil, зависимости: [String] = [],
        начинаяСMacOS: String? = nil
    ) {
        добавитьИзменение(имя, тип, выражение, функция, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS)
    }

    mutating func добавитьИзменение<Первый, each Вход, Выход>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (inout Первый, repeat each Вход) throws -> Выход, импорт: String? = nil, зависимости: [String] = [], главныйАктор: Bool,
        начинаяСMacOS: String? = nil
    ) {
        var ссылки: [Int] = [1]
        var номер = 1
        for типВхода in repeat (each Вход).self {
            номер += 1
            if !(типВхода is any Decodable.Type) { ссылки.append(номер) }
        }
        зарегистрировать(имя, тип, выражение, изменяет: true, выход: Выход.self, ссылки: ссылки,
                          импорт: импорт, зависимости: зависимости, главныйАктор: главныйАктор, начинаяСMacOS: начинаяСMacOS)
        функции[имя] = { память, аргументы in try память.изменить(аргументы, функция, операция: имя) }
    }

    #if FUMA_MACOS || FUMA_SEQUENCE
    private var сПредставлением = Set<String>()

    mutating func добавитьСПредставлением<each Вход: Decodable, Выход, Вид: Encodable>(
        _ имя: String, _ тип: String, _ выражение: String,
        _ функция: @escaping @MainActor @Sendable (repeat each Вход) throws -> Выход,
        _ представление: String, _ вид: @escaping @MainActor @Sendable (Выход) -> Вид
    ) {
        сПредставлением.insert(имя)
        let ключ = String(reflecting: имя)
        let команда = "    try обработать(\(ключ)) { args in try вызватьСПредставлением(&память, \(ключ), args, \(выражение), \(представление)) }"
        зарегистрировать(имя, тип, выражение, команда: команда, выход: Вид.self, ссылки: [],
                         импорт: "Swift", зависимости: [], главныйАктор: true, начинаяСMacOS: nil)
        функции[имя] = { память, аргументы in
            try вызватьСПредставлением(&память, имя, аргументы, функция, вид)
        }
    }
    #endif

    private mutating func зарегистрировать(_ имя: String, _ тип: String, _ выражение: String, команда: String? = nil,
                                            изменяет: Bool = false, ожидает: Bool = false, выход: Any.Type, ссылки: [Int], импорт: String?, зависимости: [String],
                                            главныйАктор: Bool, начинаяСMacOS: String?) {
        let начинаяСMacOS = начинаяСMacOS ?? версияОбщихМодулей
        let короткое = сократить(имя)
        записи.append(Запись(операция: имя, короткоеИмя: короткое, возвращает: тип,
                             требуетСохранения: выход == Void.self || выход is any Encodable.Type ? nil : true,
                             ссылки: ссылки.isEmpty ? nil : ссылки, главныйАктор: главныйАктор ? true : nil,
                             начинаяСMacOS: начинаяСMacOS))
        if ожидает { ожидания.insert(имя) }
        let функция = ожидает ? "await выполнитьОжидание" : изменяет ? "выполнитьИзменение" : "выполнить"
        var вызов = команда ?? "    try \(функция)(&память, \"\(имя)\", \(выражение))"
        if let версия = начинаяСMacOS {
            вызов = """
                if #available(macOS \(версия), *) {
                \(вызов)
                } else {
                    try обработать("\(имя)") { _ in throw ПамятьAPI.Отказ.имя }
                }
            """
        }
        инструкции[имя] = ([импорт ?? String(имя.prefix { $0 != "." })] + зависимости, вызов)
    }

    /// В исходник попадают только выражения из собранных привязок.
    func перевести(_ операции: [String]) throws -> String {
        try исходники(операции, раздельно: false)["main.swift"]!
    }

    func исходники(_ операции: [String], раздельно: Bool) throws -> [String: String] {
        guard !операции.isEmpty else { throw Отказ.аргументы }
        let сокращения = Set(операции.filter { $0.hasPrefix("sha256:") }).sorted()
        let операции = try операции.map(полноеИмя)
        #if os(Linux)
        var модули: Set<String> = ["Foundation", "Glibc"]
        #else
        var модули: Set<String> = ["Foundation", "Darwin"]
        #endif
        var файлы: [[String]: [String]] = [:]
        var части: [String] = []
        let ожидает = операции.contains { ожидания.contains($0) }
        var предыдущая: [String]?
        for (индекс, имя) in операции.enumerated() {
            let инструкция: (модули: [String], код: String)
            if имя == "освободить-значение" {
                инструкция = (["Foundation"], "    try освободить(&память)")
            } else if let запись = инструкции[имя] {
                инструкция = запись
            } else { throw Отказ.имя }
            if !раздельно { модули.formUnion(инструкция.модули) }
            let группа = раздельно ? Set(инструкция.модули + ["Foundation"]).sorted() : []
            if группа != предыдущая || индекс.isMultiple(of: 48) {
                if let предыдущая { файлы[предыдущая, default: []].append("}") }
                файлы[группа, default: []].append("@MainActor func часть\(индекс)(_ память: inout ПамятьAPI)\(ожидает ? " async" : "") throws {")
                части.append("    try \(ожидает ? "await " : "")часть\(индекс)(&память)")
                предыдущая = группа
            }
            файлы[группа, default: []].append(инструкция.код)
        }
        if let предыдущая { файлы[предыдущая, default: []].append("}") }
        var результат: [String: String] = [:]
        var строки = модули.sorted().map { "import " + $0 } + [текстПамятиAPI]
        if !сокращения.isEmpty {
            строки += ["private func полноеИмя(_ ключ: String) -> String {", "    switch ключ {"]
            for ключ in сокращения {
                let имя = try полноеИмя(ключ)
                строки.append("    case \(String(reflecting: ключ)): return \(String(reflecting: имя))")
            }
            строки += ["    default: return ключ", "    }", "}"]
        }
        let типСодержимого = операции.contains("тип-содержимого")
        if типСодержимого { строки.append(текстТипаСодержимогоAPI) }
        строки.append(Self.обработчик(сокращения.isEmpty ? "запрос.операция" : "полноеИмя(запрос.операция)", типСодержимого: типСодержимого))
        #if FUMA_MACOS || FUMA_EDITS
        let редактор = операции.contains { $0.hasPrefix("FUMA.Editor.") }
        #if FUMA_MACOS || FUMA_SELECTION
        if редактор { строки.append(текстРедактораAPI) }
        #endif
        if редактор || операции.contains(where: { $0.hasPrefix("FUMA.Edit.") }) {
            строки.append(текстПравкиAPI)
        }
        #endif
        #if FUMA_MACOS || FUMA_SEQUENCE
        if операции.contains(where: сПредставлением.contains) { строки.append(текстПредставленияAPI) }
        if операции.contains(where: {
            $0.hasPrefix("FUMA.Function.") || $0.hasPrefix("Swift.Sequence.") ||
            (($0.hasPrefix("Swift.Dictionary.") || $0.hasPrefix("Swift.Optional.")) && $0.contains("->")) ||
            (($0.hasPrefix("Swift.Collection.") || $0.hasPrefix("Swift.BidirectionalCollection.")) && $0.contains("->"))
        }) {
            строки.append(текстФункцииAPI)
        }
        #endif
        #if FUMA_MACOS || FUMA_SELECTION
        #if FUMA_UIKIT_SELECTION
        let выделение = операции.contains { ключиВыделенияAPI.contains($0) || ключиВыделенияUIKit.contains($0) }
        #else
        let выделение = операции.contains(where: ключиВыделенияAPI.contains)
        #endif
        if выделение { строки.append(текстВыделенияAPI) }
        #elseif FUMA_TEXT
        let выделение = false
        #endif
        #if FUMA_MACOS || FUMA_TEXT || FUMA_SELECTION
        if выделение || операции.contains(where: ключиДиапазонаТекстаAPI.contains) {
            строки.append(текстДиапазонаТекстаAPI)
        }
        #endif
        #if FUMA_MACOS
        if операции.contains(where: { $0.hasPrefix("FUMA.Metal.") }) {
            строки.append(текстРастраMetal)
        }
        if операции.contains(where: { $0.hasPrefix("FUMA.Web.") }) {
            строки.append(текстБраузераAPI)
        }
        if операции.contains(where: { $0.hasPrefix("FUMA.Codex.") }) {
            строки.append(текстОкнаAPI)
        }
        #endif
        if раздельно {
            let группы = файлы.keys.sorted { $0.lexicographicallyPrecedes($1) }
            for (номер, группа) in группы.enumerated() {
                let импорты = группа.map { "import " + $0 }
                результат["часть-\(номер).swift"] = (импорты + файлы[группа]!).joined(separator: "\n") + "\n"
            }
        } else {
            строки += файлы[[]]!
        }
        строки += ["do {", "    var память = ПамятьAPI()"] + части
        строки += ["    guard getchar() == EOF else { throw Отказ.поток }",
                   "} catch {", "    exit(2)", "}", ""]
        результат["main.swift"] = строки.joined(separator: "\n")
        return результат.mapValues { "// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.\n" + $0 }
    }

    private static func обработчик(_ операция: String, типСодержимого: Bool) -> String {
        let дополнительныйОтказ = типСодержимого ? "\n    } catch let отказ as ОтказТипаСодержимого {\n        ответ.ошибка = отказ.rawValue" : ""
        return """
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
                guard байт != EOF, строка.count < \(ПотокНативныхВызовов.пределСтроки) else { throw Отказ.поток }
                строка.append(UInt8(байт))
            }
            let декодер = JSONDecoder()
            let запрос = try декодер.decode(Запрос.self, from: строка)
            guard \(операция) == имя, !запрос.id.isEmpty else { throw Отказ.поток }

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
                ответ.ошибка = отказ.rawValue\(дополнительныйОтказ)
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
        """
    }

    @MainActor func вызвать(_ имя: String, аргументы: [String: String], память: inout ПамятьAPI) async throws -> String {
        let имя = try полноеИмя(имя)
        if имя == "освободить-значение" { return try память.освободить(аргументы) }
        if имя == "каталог-функций" {
            guard Set(аргументы.keys).isSubset(of: ["начало", "префикс"]),
                  let начало = Int(аргументы["начало"] ?? "0"), начало >= 0
            else { throw Отказ.аргументы }
            let префикс = аргументы["префикс"] ?? ""
            let список = префикс.isEmpty ? записи : записи.filter { $0.операция.hasPrefix(префикс) }
            guard начало <= список.count else { throw Отказ.аргументы }
            let конец = начало + min(32, список.count - начало)
            return try ПамятьAPI.строка(Страница(
                всего: список.count, функции: Array(список[начало..<конец]), далее: конец < список.count ? конец : nil))
        }
        guard let функция = функции[имя] else { throw Отказ.имя }
        return try await функция(&память, аргументы)
    }
}
