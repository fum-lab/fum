import Foundation

extension ПроверкаSDK.Библиотеки {
    typealias Запись = ПроверкаSDK.Регистрация

    // Граница файла важна для разрешения имён Swift.
    private struct Группа: Hashable {
        let модуль: String
        let цели: [String]
        let импорты: [String]

        var имя: String {
            let поля = [модуль] + цели + [""] + импорты
            let хеш = ХешSDK.байты(Data(поля.joined(separator: "\n").utf8))
            return "б" + хеш.prefix(12).map { String(format: "%02x", $0) }.joined()
        }
    }

    // Библиотека передаёт типизированные функции владельцу памяти.
    // Протокол Swift не допускает значений по умолчанию. Из одного описания
    // получаем требование и короткую форму для неизменных строк регистрации.
    static func интерфейсРегистрации(дляСверки: Bool = false) -> String {
        var требования = [String](), методы = [String]()
        for имя in ["добавить", "добавитьОжидание", "добавитьИзменение"] {
            let меняет = имя == "добавитьИзменение"
            let эффект = имя == "добавитьОжидание" ? "async throws" : "throws"
            for главный in [false, true] {
                let типы = ((меняет ? ["Первый"] : []) + ["each Вход", "Выход"])
                    .map { $0 + (главный ? "" : ": Sendable") }.joined(separator: ", ")
                let вход = (меняет ? "inout Первый, " : "") + "repeat each Вход"
                let актор = главный ? "@MainActor " : ""
                let функция = "@escaping \(актор)@Sendable (\(вход)) \(эффект) -> Выход"
                let параметры = [("импорт", "String?", "nil"), ("зависимости", "[String]", "[]")]
                    + (главный ? [("главныйАктор", "Bool", "")] : [])
                    + [("начинаяСMacOS", "String?", "nil"), ("условиеApple", "String?", "nil")]
                func заголовок(_ краткий: Bool) -> String {
                    let поля = параметры.map { метка, тип, значение in
                        метка + ": " + тип + (краткий && !значение.isEmpty ? " = " + значение : "")
                    }
                    return "    mutating func \(имя)<\(типы)>(\n"
                        + "        _ имя: String, _ тип: String, _ выражение: String,\n"
                        + "        _ функция: \(функция),\n        " + поля.joined(separator: ", ") + "\n    )"
                }
                требования.append(заголовок(false))
                let поля = параметры.map { $0.0 + ": " + $0.0 }.joined(separator: ", ")
                let фильтр = дляСверки ? "        guard !пропустить.contains(имя) else { return }\n" : ""
                методы.append("    package " + заголовок(true).dropFirst(4) + " {\n" + фильтр
                    + "        приёмник.\(имя)(имя, тип, выражение, функция,\n            \(поля))\n    }")
            }
        }
        let интерфейс = ([меткаПривязок, владелецВызова(общий: true), "", "package protocol ПриёмникSDK {"] + требования
            + ["}", "", "package struct ПоставщикSDK<Приёмник: ПриёмникSDK> {",
               "    package var приёмник: Приёмник",
               дляСверки
                   ? "    private let пропустить: Set<String>\n    package init(приёмник: Приёмник, пропустить: Set<String> = []) { self.приёмник = приёмник; self.пропустить = пропустить }"
                   : "    package init(приёмник: Приёмник) { self.приёмник = приёмник }"]
            + методы + ["}", ""]).joined(separator: "\n")
        guard дляСверки else { return интерфейс }
        // В отдельных пакетах поставщик пересекает границу видимости package.
        let печать = требования.map { "    public " + $0.dropFirst(4) + " { print(имя) }" }
        return интерфейс.replacingOccurrences(of: "package ", with: "public ")
            + (["public struct СверкаSDK: ПриёмникSDK {", "    public init() {}"]
               + печать + ["}", ""]).joined(separator: "\n")
    }

    // Порядок частей сохраняет порядок регистрации в исходном каталоге.
    static let группыSDK = ["A_C", "C_D", "D_G", "G_M", "M_S", "S_T", "T_z"]

    static func входБиблиотеки(_ группа: String?) throws -> String {
        var код = [меткаПривязок, "#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)", "import БиблиотекаSDK"]
        if let группа {
            guard группыSDK.contains(группа) else { throw Отказ("Неизвестная группа SDK") }
            код += ["@available(macOS 27.3, *)", "extension ПоставщикSDK {",
                    "    package mutating func подключить\(группа)() { подключитьГруппу() }", "}"]
        } else {
            код += ["import СоставSDK", "@available(macOS 27.3, *)", "extension КаталогAPI {",
                    "    mutating func подключитьОбщиеМодули(пропустить: Set<String>) {",
                    "        подключитьSDK(&self, пропустить: пропустить)", "    }", "}"]
        }
        return (код + ["#endif", ""]).joined(separator: "\n")
    }

    static func часть(_ имя: String, _ импорты: [String], _ записи: [Запись], выпуск: Bool = false,
                      библиотека: Bool = false, шаг: Int = 48, импортыПеревода: [String] = []) -> String {
        let начала = stride(from: 0, to: записи.count, by: шаг)
        var код = [меткаПривязок, "// Создано генератором фум-привязки из карточек API."] + импорты
        let доступность = выпуск ? ["    @available(macOS 27.3, *)"] : []
        if выпуск { код.insert("#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)", at: 1) }
        let тип = библиотека ? "ПоставщикSDK" : "КаталогAPI"
        код += ["", "extension \(тип) {"] + доступность + ["    mutating func \(имя)() {"]
        if импортыПеревода.isEmpty {
            for i in начала { код.append("        часть\(i)()") }
        } else {
            код.append("        сИмпортамиПереводаSDK(\(String(reflecting: импортыПеревода))) { каталог in")
            for i in начала { код.append("            каталог.часть\(i)()") }
            код.append("        }")
        }
        код.append("    }")
        for i in начала {
            код += [""] + доступность + ["    private mutating func часть\(i)() {"]
            код += записи[i..<min(i + шаг, записи.count)].map(\.строка)
            код.append("    }")
        }
        return (код + ["}"] + (выпуск ? ["#endif", ""] : [""])).joined(separator: "\n")
    }

    func файлы(основа: String) throws -> [String: Data] {
        var группы = [Группа: [Запись]]()
        for (запись, список) in цели {
            let группа = Группа(модуль: запись.модуль, цели: список.sorted(), импорты: запись.импорты)
            группы[группа, default: []].append(запись)
        }
        var файлы = ["Основа.swift": Data(основа.utf8)]
        var пути = [String: [String]]()
        var имена = Set<String>()
        for (группа, записи) in группы {
            let имя = группа.имя
            guard имена.insert(имя).inserted else { throw Отказ("Повтор имени библиотеки " + имя) }
            let путь = группа.модуль + "/" + имя + ".swift"
            let код = Self.часть(имя, группа.импорты, записи.sorted { $0.ключ < $1.ключ })
            файлы[путь] = Data(код.utf8)
            for цель in группа.цели { пути[цель, default: []].append(путь) }
        }
        for (цель, части) in пути {
            let префикс = "цели/" + цель
            let список = части.sorted()
            let состав = ["Основа.swift", префикс + ".swift"] + список
            файлы[префикс + ".txt"] = Data((состав.joined(separator: "\n") + "\n").utf8)
            let вызовы = список.map { "        " + URL(fileURLWithPath: $0).deletingPathExtension().lastPathComponent + "()" }
            let код = [меткаПривязок, "extension КаталогAPI {", "    mutating func заполнить() {"] + вызовы + ["    }", "}", ""]
            файлы[префикс + ".swift"] = Data(код.joined(separator: "\n").utf8)
        }
        guard Set(файлы.keys.map { $0.lowercased() }).count == файлы.count,
              Set(группы.keys.map { $0.модуль.lowercased() }).count == Set(группы.keys.map(\.модуль)).count
        else { throw Отказ("Коллизия регистра в библиотеке") }
        return файлы
    }

    // Сохраняем прежнюю реализацию и её более раннюю доступность.
    static func дополнение(_ записи: [Запись], база: [String: String]) throws -> [Запись] {
        try записи.filter { запись in
            guard let старая = база[запись.ключ] else { return true }
            var чистая = старая
            if let начало = старая.range(of: #", начинаяСMacOS: "[0-9.]+""#, options: [.regularExpression, .backwards]) {
                let версия = String(старая[начало].split(separator: "\"")[1])
                let хвост = старая[начало.upperBound...]
                if хвост != ")" {
                    let условие = try условиеЦелых128(macOS: версия)
                    guard хвост == ", условиеApple: \"\(условие)\")" else {
                        throw Отказ("Неизвестное условие доступности " + запись.ключ)
                    }
                }
                чистая = String(старая[..<начало.lowerBound]) + ")"
            }
            let вызов = запись.строка.split(separator: "\n").first { $0.hasPrefix("        добавить") }
            guard let вызов, вызов.utf8.elementsEqual(чистая.utf8) else {
                throw Отказ("Различаются реализации " + запись.ключ)
            }
            return false
        }
    }

    static func типВыхода(_ строка: String, _ ключ: String) throws -> String {
        let поля = строка.split(separator: "\"", maxSplits: 4, omittingEmptySubsequences: false)
        guard поля.count == 5, поля[1] == ключ, поля[2] == ", ", !поля[3].isEmpty else {
            throw Отказ("Неизвестная сигнатура " + ключ)
        }
        return String(поля[3])
    }

    static func регистрацииSwift(_ корень: URL) throws -> [Запись] {
        let общий = try Манифест(корень)
        let список = try общий.текст("цели/arm64-apple-macos27.3.txt")
        var итог = [Запись]()
        for путь in список.split(separator: "\n").map(String.init) where путь.hasPrefix("Swift/") {
            guard путь.wholeMatch(of: #/Swift/б[0-9a-f]{24}\.swift/#) != nil else {
                throw Отказ("Путь библиотеки Swift")
            }
            итог += try ПроверкаSDK.регистрации(общий.текст(путь), путь)
        }
        guard !итог.isEmpty else { throw Отказ("Нет регистраций Swift") }
        return итог
    }

    static func доступная(_ запись: Запись, _ профиль: ДоступностьSwift) throws -> Запись {
        // Плагин подключает этот выпуск под общей границей macOS 27.3.
        // У перевода отдельная цель. Учитываем ключ и возвращаемый тип,
        // сохраняя выражение и возможные директивы #if без изменений.
        guard запись.модуль == "Swift" else { return запись }
        let объявление = ДоступностьSwift.символы[запись.ключ]
        guard объявление != nil || ДоступностьSwift.типы.contains(where: { запись.строка.contains($0) })
        else { return запись }
        var строки = запись.строка.components(separatedBy: "\n")
        guard let i = строки.firstIndex(where: { $0.hasPrefix("        добавить") }) else {
            throw Отказ("Нет регистрации " + запись.ключ)
        }
        let выход = try типВыхода(строки[i], запись.ключ)
        if let ожидаемая = объявление?.регистрация, строки[i] != ожидаемая {
            throw Отказ("Вызов не совпадает с объявлением Swift " + запись.ключ)
        }
        guard let условие = try профиль.условие(запись.ключ, выход) else { return запись }
        guard строки[i].hasSuffix(")"), !строки[i].contains(", начинаяСMacOS:"),
              !строки[i].contains(", условиеApple:") else {
            throw Отказ("Неизвестное условие " + запись.ключ)
        }
        строки[i].removeLast()
        строки[i] += ", начинаяСMacOS: \"27.3\", условиеApple: \"\(условие)\")"
        return Запись(ключ: запись.ключ, строка: строки.joined(separator: "\n"), импорты: запись.импорты)
    }

    static func проверитьИсключения(_ причины: [String: String], _ ключи: Set<String>,
                                      _ прежние: [String: String]) throws {
        for (ключ, причина) in причины {
            guard ключи.contains(ключ), прежние[ключ] == nil,
                  !причина.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            else { throw Отказ("Неверное исключение " + ключ) }
        }
    }

    struct Дополнение {
        let модуль: String
        let имя: String
        let записи: [Запись]
    }

    static func модулиДополнений(_ профиль: [String: [String]], _ цель: String) throws -> [String] {
        guard цель.wholeMatch(of: /[A-Za-z0-9_][A-Za-z0-9_.-]*/) != nil,
              let имена = профиль[цель], !имена.isEmpty,
              имена.allSatisfy({ $0.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil }),
              Set(имена.map { $0.lowercased() }).count == имена.count
        else { throw Отказ("Неверный профиль дополнений " + цель) }
        return имена.sorted()
    }

    static func группыДополнения(_ модуль: String, _ охват: String, _ части: [[Запись]]) throws -> [Дополнение] {
        let строки = охват.split(separator: "\n")
        guard строки.count == 2, строки[0] == "модуль\tпроверено\tотклонено\tколлизия\tнеизвестно" else {
            throw Отказ("Неверный охват дополнения " + модуль)
        }
        let поля = строки[1].split(separator: "\t", omittingEmptySubsequences: false)
        var ключи = Set<String>()
        guard поля.count == 5, поля[0] == модуль, поля.dropFirst().allSatisfy({ (Int($0) ?? -1) >= 0 }),
              !части.isEmpty, части.allSatisfy({ !$0.isEmpty }),
              части.joined().allSatisfy({ $0.модуль == модуль && ключи.insert($0.ключ).inserted }),
              ключи.count == Int(поля[1]) else { throw Отказ("Состав дополнения " + модуль) }
        return части.enumerated().map { номер, записи in
            Дополнение(модуль: модуль, имя: "дополнение_\(модуль)_\(номер)", записи: записи)
        }
    }

    static func дополнения(_ база: URL, _ цель: String) throws -> [Дополнение] {
        let данные = try прочитать(база.appendingPathComponent("дополнения-sdk.json"))
        let профиль = try JSONDecoder().decode([String: [String]].self, from: данные)
        return try модулиДополнений(профиль, цель).flatMap { модуль in
            let путь = база.appendingPathComponent(модуль).appendingPathComponent(цель)
            let выпуск = try ПроверкаSDK.частиВыпуска(путь)
            return try группыДополнения(модуль, выпуск.охват, выпуск.части)
        }
    }

    // Изменение состава дополнений затрагивает последнюю группу.
    // Проверяем порядок до записи, чтобы не менять последовательность каталога.
    static func вызовыГруппы(_ вызовы: [String]) throws -> [String] {
        let дополнение = { (строка: String) in строка.hasPrefix("        дополнение_") }
        guard let начало = вызовы.firstIndex(where: дополнение) else { return вызовы }
        guard вызовы[начало...].allSatisfy(дополнение) else { throw Отказ("Нарушен порядок дополнений SDK") }
        return Array(вызовы[..<начало]) + ["        подключитьДополнения()", "    }", "",
               "    private mutating func подключитьДополнения() {"] + Array(вызовы[начало...])
    }

    static func штатные(_ корень: URL, _ профиль: URL, _ прежние: URL, _ выход: URL,
                        дополнительные: [URL] = [], выбор: [String]? = nil) throws {
        let файловые = прежние.deletingLastPathComponent().appendingPathComponent("ФайлыAPI.swift")
        try сформировать(корень, профиль, выход, подключены: [прежние, файловые] + дополнительные,
                         выбор: выбор, опыт: nil)
    }

    // Только потребитель знает, какие операции он уже подключил другим способом.
    static func самостоятельные(_ база: URL, _ выход: URL, _ выбор: ВыборПакетов) throws {
        try сформировать(база.appendingPathComponent("Библиотеки"),
                         база.appendingPathComponent("штатные-модули-macOS.json"), выход,
                         подключены: [], выбор: nil, опыт: выбор)
    }

    // Отдельная проверка потребителя. Она не участвует в формировании пакета.
    static func сверитьПодключение(_ приложение: URL) throws {
        let база = приложение.appendingPathComponent("Привязки")
        let ядро = приложение.appendingPathComponent("macOS/Sources/ИсполнениеОператора")
        let имена = ["ПривязкиAPI.swift", "ФайлыAPI.swift", "ДанныеBase64.swift", "КодировкиСтрок.swift"]
        try сформировать(база.appendingPathComponent("Библиотеки"),
                         база.appendingPathComponent("штатные-модули-macOS.json"), nil,
                         подключены: имена.map { ядро.appendingPathComponent($0) }, выбор: nil, опыт: nil)
    }

    private static func сформировать(_ корень: URL, _ профиль: URL, _ выход: URL?,
                                    подключены: [URL], выбор: [String]?, опыт: ВыборПакетов?) throws {
        let библиотека = выбор != nil || опыт != nil
        var выборка = [ЧастьПакета]()
        let нужны = Set(выбор ?? [])
        let файлВерсий = профиль.deletingLastPathComponent().appendingPathComponent("доступность-Swift.json")
        let версииSwift = try ДоступностьSwift(данные: прочитать(файлВерсий))
        let файлПричин = профиль.deletingLastPathComponent().appendingPathComponent("недоступные-символы-macOS.json")
        let причины = try JSONDecoder().decode([String: String].self, from: прочитать(файлПричин))
        let части = try JSONDecoder().decode([String: Int].self, from: прочитать(профиль))
        let общий = try Манифест(корень)
        let список = try общий.текст("цели/arm64-apple-macos27.3.txt")
        var база = [String: String]()
        for файл in подключены {
            for строка in String(decoding: try прочитать(файл), as: UTF8.self).split(separator: "\n")
                where строка.hasPrefix("        добавить") {
                let поля = строка.split(separator: "\"", maxSplits: 2)
                guard поля.count == 3, база.updateValue(String(строка), forKey: String(поля[1])) == nil
                else { throw Отказ("Неоднозначная исходная регистрация") }
            }
        }
        var модули = Set<String>(), ключи = Set<String>(), вызовы = [String]()
        var файлы = [String: String]()
        let условие = "#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)"
        func подключить(_ модуль: String, _ записи: [Запись], _ имена: [String]) throws {
            guard let первая = записи.first, записи.allSatisfy({
                $0.модуль == модуль && ключи.insert($0.ключ).inserted
            }) else { throw Отказ("Состав группы " + модуль) }
            let отобранные = try дополнение(записи, база: база)
            guard выход != nil else { return }
            let новые = try отобранные.map { try доступная($0, версииSwift) }
            let число = имена.count
            for (i, имя) in имена.enumerated() {
                if выбор != nil && !нужны.contains(имя) { continue }
                if let опыт, !опыт.включает(модуль) { continue }
                guard файлы[имя + ".swift"] == nil else { throw Отказ("Повтор части " + имя) }
                let от = новые.count * i / число, до = новые.count * (i + 1) / число
                let доступные = новые[от..<до].filter { причины[$0.ключ] == nil }
                let текст = часть(имя, первая.импорты, доступные, библиотека: библиотека, шаг: опыт?.шаг(модуль) ?? 48)
                    .replacingOccurrences(of: "\nextension ", with: "\n@available(macOS 27.3, *)\nextension ")
                let импорт = библиотека ? "import БиблиотекаSDK\n" : ""
                файлы[имя + ".swift"] = меткаПривязок + "\n" + условие + "\n" + импорт
                    + текст.dropFirst(меткаПривязок.count + 1) + "#endif\n"
                if опыт != nil, let код = файлы[имя + ".swift"] {
                    выборка.append((модуль, имя, код))
                }
                вызовы.append("        " + имя + "()")
            }
        }
        for путь in список.split(separator: "\n").dropFirst(2).map(String.init) {
            let модуль = String(путь.prefix { $0 != "/" })
            guard let основное = части[модуль] else { continue }
            let число = части[путь] ?? основное
            if части[путь] != nil { модули.insert(путь) }
            guard (1...64).contains(число),
                  путь.wholeMatch(of: #/[A-Za-z_][A-Za-z0-9_]*/б[0-9a-f]{24}\.swift/#) != nil
            else { throw Отказ("Имя или число частей " + путь) }
            let группа = URL(fileURLWithPath: путь).deletingPathExtension().lastPathComponent
            let записи = try ПроверкаSDK.регистрации(общий.текст(путь), путь)
            модули.insert(модуль)
            try подключить(модуль, записи, (0..<число).map { группа + "_" + String($0) })
        }
        guard !части.isEmpty, модули == Set(части.keys) else { throw Отказ("Неполный профиль") }
        for группа in try дополнения(профиль.deletingLastPathComponent(), "arm64-apple-macos27.3") {
            try подключить(группа.модуль, группа.записи, [группа.имя])
        }
        try проверитьИсключения(причины, ключи, база)
        guard let выход else { return }
        if let опыт {
            let состав = Set(выборка.map(\.модуль))
            guard опыт.модули.isSubset(of: состав) else { throw Отказ("Нет запрошенного фреймворка") }
            if опыт.сравнение { try проверитьМестоСравнения(выход) }
            let выпуск = try пакеты(выборка, сравнение: опыт.сравнение)
            print("Модулей SDK", состав.count, "частей", выборка.count,
                  "манифестов", выпуск.keys.filter { $0.hasSuffix("Package.swift") }.count)
            try записатьПакеты(выпуск, в: выход, запись: опыт.запись)
            return
        }
        if let выбор {
            guard !выбор.isEmpty, выбор.count == нужны.count,
                  вызовы == выбор.map({ "        " + $0 + "()" }) else { throw Отказ("Неверный состав группы SDK") }
        }
        var код = [меткаПривязок, условие]
        if библиотека { код.append("import БиблиотекаSDK") }
        if библиотека { вызовы = try вызовыГруппы(вызовы) }
        let метод = библиотека ? "подключитьГруппу" : "подключитьОбщиеМодули"
        код += ["@available(macOS 27.3, *)", библиотека ? "extension ПоставщикSDK {" : "extension КаталогAPI {",
                "    mutating func \(метод)() {"] + вызовы + ["    }", "}", "#endif", ""]
        файлы["ОбщиеМодули.swift"] = код.joined(separator: "\n")
        for (имя, код) in файлы {
            let адрес = выход.appendingPathComponent(имя)
            let данные = Data(код.utf8)
            // Foundation нормализует системный префикс каталога SwiftPM.
            // Сравниваем имя с путём внутри уже разрешённого каталога вывода.
            if FileManager.default.fileExists(atPath: адрес.path) {
                let ожидаемый = выход.resolvingSymlinksInPath().appendingPathComponent(имя)
                guard адрес.resolvingSymlinksInPath().path == ожидаемый.path,
                      try адрес.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
                else { throw Отказ("Подмена выхода " + имя) }
                let старые = try Data(contentsOf: адрес)
                guard старые.starts(with: (меткаПривязок + "\n").utf8) else { throw Отказ("Чужой файл " + имя) }
                if старые != данные { try данные.write(to: адрес, options: .atomic) }
            } else {
                try данные.write(to: адрес, options: .withoutOverwriting)
            }
        }
    }

    static func общий(_ файлы: Set<String>) throws -> Bool {
        guard файлы.contains("библиотека.tsv") else { return false }
        guard файлы.subtracting(["README.md"]) == ["библиотека.tsv", "SHA256SUMS", "охват.tsv"]
        else { throw Отказ("Смешанный или неполный выпуск") }
        return true
    }

    static func исходники(_ выпуск: URL) throws -> [String: Data]? {
        let состав = Set(try FileManager.default.contentsOfDirectory(atPath: выпуск.path))
        guard try общий(состав) else { return nil }
        return try восстановить(выпуск, создатьКарту: false).файлы
    }

    static func упаковать(_ номера: [Int]) -> String {
        var начало = 0, код = ""
        while начало < номера.count {
            var конец = начало + 1
            while конец < номера.count, номера[конец] == номера[начало] { конец += 1 }
            код += "\(номера[начало])\t\(конец - начало)\n"
            начало = конец
        }
        return код
    }

    static func номера(_ код: String, частей: Int, записей: Int) throws -> [Int] {
        var результат = [Int]()
        for строка in код.split(separator: "\n") {
            let поля = строка.split(separator: "\t")
            guard поля.count == 2, let номер = Int(поля[0]), номер >= 0, номер < частей,
                  let длина = Int(поля[1]), длина > 0, длина <= записей - результат.count
            else { throw Отказ("Повреждён адрес регистрации") }
            результат += repeatElement(номер, count: длина)
        }
        guard частей > 0, результат.count == записей, Set(результат).count == частей,
              упаковать(результат) == код else { throw Отказ("Неполная карта частей") }
        return результат
    }

    private static func прочитать(_ файл: URL) throws -> Data {
        guard файл.path == файл.resolvingSymlinksInPath().path,
              try файл.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else {
            throw Отказ("Недопустимый файл " + файл.lastPathComponent)
        }
        return try Data(contentsOf: файл)
    }

    private static func хеш(_ данные: Data) -> String {
        ХешSDK.байты(данные).map { String(format: "%02x", $0) }.joined()
    }

    // Храним выборку ссылками на полные регистрации общего выпуска.
    struct ПереносимыйНабор: Codable {
        let ключи: [String]
        let sha256: String

        fileprivate static func код(_ ключи: [String], _ библиотека: [String: String]) throws -> String {
            guard !ключи.isEmpty, ключи == Set(ключи).sorted() else { throw Отказ("Неверный порядок или состав ключей") }
            let записи = try ключи.map { ключ -> Запись in
                guard ключ.hasPrefix("Foundation."), let строка = библиотека[ключ] else { throw Отказ("Нет ключа " + ключ) }
                return Запись(ключ: ключ, строка: строка, импорты: ["import Foundation"])
            }
            return часть("подключитьПереносимыеТипы", ["import Foundation"], записи)
        }

        func восстановить(_ библиотека: [String: String]) throws -> String {
            let код = try Self.код(ключи, библиотека)
            guard хеш(Data(код.utf8)) == sha256 else { throw Отказ("Изменился исходник переносимых привязок") }
            return код
        }
    }

    static func совпадения(_ apple: [String: String], _ linux: [String: String],
                           библиотека: [String: String]) throws -> ПереносимыйНабор {
        let ключи = apple.keys.filter { ключ in
            guard let а = apple[ключ], let б = linux[ключ], let в = библиотека[ключ] else { return false }
            return а.utf8.elementsEqual(б.utf8) && а.utf8.elementsEqual(в.utf8)
        }.sorted()
        let код = try ПереносимыйНабор.код(ключи, библиотека)
        return ПереносимыйНабор(ключи: ключи, sha256: хеш(Data(код.utf8)))
    }

    static func результатыВыпускаFoundation(_ корень: URL) throws -> [String: String?] {
        try foundation(корень, nil).mapValues { строка -> String? in
            let части = строка.split(separator: "\"", maxSplits: 4, omittingEmptySubsequences: false)
            guard части.count == 5, части[2] == ", " else { return nil }
            return String(части[3])
        }
    }

    private static func foundation(_ корень: URL, _ ключи: Set<String>?) throws -> [String: String] {
        try регистрацииМодуля(корень, "Foundation", ключи)
    }

    private static func регистрацииМодуля(_ корень: URL, _ модуль: String, _ ключи: Set<String>?) throws -> [String: String] {
        try выбранные(корень, [модуль], ключи).mapValues(\.строка)
    }

    private static func выбранные(_ корень: URL, _ модули: Set<String>, _ ключи: Set<String>?) throws -> [String: Запись] {
        guard модули.allSatisfy({ $0.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil }) else { throw Отказ("Имя модуля") }
        let общий = try Манифест(корень)
        let пути = try общий.текст("цели/arm64-apple-macos27.3.txt").split(separator: "\n")
        var итог = [String: Запись]()
        for путь in пути.map(String.init) {
            let модуль = String(путь.prefix { $0 != "/" })
            guard модули.contains(модуль) else { continue }
            guard путь.dropFirst(модуль.count + 1).wholeMatch(of: /б[0-9a-f]{24}\.swift/) != nil
            else { throw Отказ("Имя части " + модуль) }
            for запись in try ПроверкаSDK.регистрации(общий.текст(путь), путь, ключи) {
                guard запись.модуль == модуль, итог.updateValue(запись, forKey: запись.ключ) == nil
                else { throw Отказ("Чужая или повторная регистрация " + запись.ключ) }
            }
        }
        return итог
    }

    static func выборкаМодуля(_ корень: URL, модуль: String, подключение: String, ключи: Set<String>,
                             пространствоКлючей: String? = nil) throws -> String {
        guard !ключи.isEmpty, подключение.wholeMatch(of: /[\p{L}_][\p{L}\p{N}_]*/) != nil
        else { throw Отказ("Неверная выборка библиотеки") }
        let записи = try выбранные(корень, [модуль], ключи)
        if let пропущенный = ключи.subtracting(записи.keys).sorted().first {
            throw Отказ("В библиотеке нет " + пропущенный)
        }
        let порядок = записи.values.sorted { $0.ключ < $1.ключ }
        let вывод: [Запись]
        if let пространствоКлючей, пространствоКлючей != модуль {
            guard пространствоКлючей.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil
            else { throw Отказ("Неверное пространство ключей") }
            вывод = try порядок.map { запись in
                let ключ = пространствоКлючей + запись.ключ.dropFirst(модуль.count)
                guard let место = запись.строка.range(of: String(reflecting: запись.ключ))
                else { throw Отказ("Не найден литерал ключа " + запись.ключ) }
                let строка = запись.строка.replacingCharacters(in: место, with: String(reflecting: ключ))
                return Запись(ключ: ключ, строка: строка, импорты: запись.импорты)
            }
        } else {
            вывод = порядок
        }
        return часть(подключение, Set(вывод.flatMap(\.импорты)).sorted(), вывод)
    }

    struct СверкаДубликатов: Encodable {
        var совпадают: [String] = []
        var различаются: [String] = []
        var нетВБиблиотеке: [String] = []
    }

    static func сверитьДубликаты(_ корень: URL, исходники: [URL], модули: [String: String]) throws -> СверкаДубликатов {
        guard !исходники.isEmpty, (Array(модули.keys) + Array(модули.values)).allSatisfy({
            $0.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil
        }) else { throw Отказ("Неверные параметры сверки дубликатов") }

        var местные = [Запись]()
        var ключи = Set<String>()
        for файл in исходники {
            let данные = try прочитать(файл)
            guard let код = String(data: данные, encoding: .utf8), код.hasPrefix(меткаПривязок + "\n")
            else { throw Отказ("Ожидался сгенерированный исходник " + файл.lastPathComponent) }
            for запись in try ПроверкаSDK.регистрации(код, файл.lastPathComponent) {
                guard ключи.insert(запись.ключ).inserted else { throw Отказ("Повтор " + запись.ключ) }
                местные.append(запись)
            }
        }
        guard !местные.isEmpty else { throw Отказ("Нет регистраций для сверки") }

        func общийМодуль(_ имя: String) -> String { модули[имя] ?? имя }
        func общийКлюч(_ запись: Запись) -> String {
            общийМодуль(запись.модуль) + запись.ключ.dropFirst(запись.модуль.count)
        }
        func нормальныеИмпорты(_ импорты: [String]) -> Set<String> {
            Set(импорты.map { строка in
                let имя = String(строка.dropFirst("import ".count))
                return "import " + общийМодуль(имя)
            })
        }

        let общие = try выбранные(корень, Set(местные.map { общийМодуль($0.модуль) }), Set(местные.map(общийКлюч)))
        var итог = СверкаДубликатов()
        for запись in местные.sorted(by: { $0.ключ < $1.ключ }) {
            let ключ = общийКлюч(запись)
            guard let общая = общие[ключ] else {
                итог.нетВБиблиотеке.append(запись.ключ)
                continue
            }
            guard let место = запись.строка.range(of: String(reflecting: запись.ключ))
            else { throw Отказ("Не найден литерал ключа " + запись.ключ) }
            let строка = запись.строка.replacingCharacters(in: место, with: String(reflecting: ключ))
            if строка.utf8.elementsEqual(общая.строка.utf8),
               нормальныеИмпорты(запись.импорты) == нормальныеИмпорты(общая.импорты) {
                итог.совпадают.append(запись.ключ)
            } else {
                итог.различаются.append(запись.ключ)
            }
        }
        return итог
    }

    // Поток выбирает только ключи. Выражения и импорты берутся из проверенных частей выпуска.
    private static func записиПотока(_ корень: URL, сКодами: Bool, недоступные: [String: String],
                                     читать: () throws -> Data?) throws -> [Запись] {
        struct Запрос: Decodable { let id: String; let операция: String; let аргументы: [String: String] }
        let декодер = JSONDecoder()
        var строка = Data(), число = 0, ключи = Set<String>()
        while let блок = try читать(), !блок.isEmpty {
            for байт in блок {
                if байт != 10 {
                    guard строка.count < 4096 else { throw Отказ("Длинная строка \(число + 1)") }
                    строка.append(байт)
                    continue
                }
                число += 1
                guard число <= 65536, let запрос = try? декодер.decode(Запрос.self, from: строка), !запрос.id.isEmpty
                else { throw Отказ("Неверный запрос или превышен предел в строке \(число)") }
                if запрос.операция != "освободить-значение" { ключи.insert(запрос.операция) }
                строка.removeAll(keepingCapacity: true)
            }
        }
        guard строка.isEmpty, !ключи.isEmpty else { throw Отказ("Нужны операции SDK и конечный перевод строки") }
        try проверитьИсключения(недоступные, ключи, [:])
        let модули = Set(ключи.map { String($0.prefix { $0 != "." }) })
        var каталог = try выбранные(корень, модули, ключи)
        if сКодами {
            let нужны = Set(ключи.subtracting(каталог.keys).map { String($0.prefix { $0 != "." }) })
            for код in try доступныеКоды(выбранные(корень, нужны, nil), нужны: ключи) where код.новое {
                каталог[код.чтение.ключ] = код.чтение
            }
        }
        let записи = try ключи.sorted().map { ключ in
            if let причина = недоступныеКонструкторы[ключ] { throw Отказ(ключ + " — " + причина) }
            guard let запись = каталог[ключ], запись.ключ.utf8.elementsEqual(ключ.utf8)
            else { throw Отказ("Нет точного ключа SDK " + ключ) }
            return применитьНедоступность(запись, недоступные)
        }
        return записи
    }

    // Одинаковые имена типов из разных импортов должны разрешаться в своих файлах.
    static func файлыПотока(_ корень: URL, сКодами: Bool, недоступные: [String: String] = [:],
                             читать: () throws -> Data?) throws -> Data {
        let записи = try записиПотока(корень, сКодами: сКодами, недоступные: недоступные, читать: читать)
        let группы = Dictionary(grouping: записи, by: \.импорты)
        var файлы = [String: String]()
        var основа = [меткаПривязок, "extension КаталогAPI {", "    mutating func модуль1() {"]
        for (i, импорты) in группы.keys.sorted(by: { $0.lexicographicallyPrecedes($1) }).enumerated() {
            let имя = "подключитьЧасть\(i)"
            файлы["часть-\(i).swift"] = часть(имя, импорты, группы[импорты]!)
            основа.append("        \(имя)()")
        }
        файлы["Основа.swift"] = (основа + ["    }", "}", ""]).joined(separator: "\n")
        return try описание(файлы)
    }

    static func регистрацииПотока(_ корень: URL, сКодами: Bool = false, недоступные: [String: String] = [:],
                                   читать: () throws -> Data?) throws -> String {
        let записи = try записиПотока(корень, сКодами: сКодами, недоступные: недоступные, читать: читать)
        return часть("модуль1", Set(записи.flatMap(\.импорты)).sorted(), записи)
    }

    static func регистрацииВыпускаSwift(_ корень: URL, недоступные: [String: String]) throws -> String {
        let записи = try регистрацииSwift(корень).sorted { $0.ключ < $1.ключ }
        let ключи = Set(записи.map(\.ключ))
        guard ключи.count == записи.count else { throw Отказ("Повтор ключа в выпуске Swift") }
        try проверитьИсключения(недоступные, ключи, [:])
        let профиль = записи.map { применитьНедоступность($0, недоступные) }
        return часть("модуль1", Set(профиль.flatMap(\.импорты)).sorted(), профиль)
    }

    struct ИмпортыЦели: Decodable {
        let отсутствуют: [String]
        let дополняют: [String]
    }

    static func регистрацииВыпускаSDK(_ корень: URL, _ модуль: String, _ импорты: ИмпортыЦели,
                                      недоступные: [String: String], дополнения: [Запись] = [],
                                      главныйАктор: [String] = [], кодировкиLinux: [String: String] = [:],
                                      локалиLinux: [String: ПереносЛокали] = [:], вызовыLinux: [String] = [],
                                      календариLinux: ПроверкаКалендарей? = nil) throws -> String {
        let записи = try выбранные(корень, [модуль], nil)
        let новыеКлючи = Set(дополнения.map(\.ключ))
        guard новыеКлючи.count == дополнения.count, новыеКлючи.isDisjoint(with: записи.keys),
              дополнения.allSatisfy({ $0.модуль == модуль }) else { throw Отказ("Повтор или чужой модуль в дополнениях") }
        let отсутствуют = Set(импорты.отсутствуют.map { "import " + $0 })
        let дополняют = Set(импорты.дополняют.map { "import " + $0 })
        let библиотека = Set(записи.values.flatMap(\.импорты))
        guard !записи.isEmpty,
              (импорты.отсутствуют + импорты.дополняют).allSatisfy({
                  $0.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil
              }),
              отсутствуют.count == импорты.отсутствуют.count, дополняют.count == импорты.дополняют.count,
              отсутствуют.isSubset(of: библиотека), отсутствуют.isDisjoint(with: дополняют),
              отсутствуют.isDisjoint(with: дополнения.flatMap(\.импорты))
        else { throw Отказ("Неверные импорты или пустой выпуск " + модуль) }

        let отказыИмпортов = записи.compactMapValues { запись -> String? in
            let причины = отсутствуют.intersection(запись.импорты)
            guard !причины.isEmpty else { return nil }
            return "Недоступные модули: " + причины.sorted().map { $0.dropFirst("import ".count) }.joined(separator: ", ")
        }
        try проверитьИсключения(недоступные, Set(записи.keys).union(новыеКлючи), отказыИмпортов)
        let отказы = отказыИмпортов.merging(недоступные) { прежний, _ in прежний }
        let изоляция = Set(главныйАктор)
        guard изоляция.count == главныйАктор.count, изоляция.isSubset(of: записи.keys),
              изоляция.isDisjoint(with: отказы.keys) else { throw Отказ("Неверные ключи изоляции общего выпуска SDK") }
        let вызовы = Set(вызовыLinux)
        let перенос = Set(кодировкиLinux.keys).union(локалиLinux.keys).union(вызовы)
        guard перенос.count == кодировкиLinux.count + локалиLinux.count + вызовыLinux.count,
              перенос.isSubset(of: записи.keys), перенос.isDisjoint(with: отказы.keys),
              перенос.isDisjoint(with: изоляция) else { throw Отказ("Неверные ключи переносов Foundation Linux") }
        let конструктор = try календариLinux.map { профиль in
            let ключ = "Foundation.Calendar.init(identifier:Calendar.Identifier)"
            guard модуль == "Foundation", let запись = записи[ключ], отказы[ключ] == nil,
                  !перенос.contains(ключ), !изоляция.contains(ключ)
            else { throw Отказ("Недоступен проверяемый конструктор Calendar") }
            let имена = Set(записи.keys.compactMap {
                $0.wholeMatch(of: /Foundation\.Calendar\.Identifier\.([A-Za-z][A-Za-z0-9]*)\(\)/).map { String($0.1) }
            })
            return try проверитьКалендарьLinux(запись, профиль, имена)
        }
        let профиль = try (Array(записи.values) + дополнения).map { запись in
            if let конструктор, запись.ключ == конструктор.ключ { return конструктор }
            if изоляция.contains(запись.ключ) { return try изолироватьНаГлавномАкторе(запись) }
            if let свойство = кодировкиLinux[запись.ключ] { return try перенестиКодировкуLinux(запись, свойство) }
            if let локаль = локалиLinux[запись.ключ] { return try перенестиЛокальLinux(запись, локаль) }
            if вызовы.contains(запись.ключ) { return try перенестиВызовLinux(запись) }
            return применитьНедоступность(запись, отказы)
        }
            .sorted { $0.ключ < $1.ключ }
        let импортыСборки = дополняют.union(профиль.flatMap(\.импорты)).sorted()
        return часть("модуль1", импортыСборки, профиль, импортыПеревода: импорты.дополняют.sorted())
    }

    struct ПроверкаКалендарей: Decodable {
        let моменты: [Int]
        let компоненты: [String: [[Int]]]
    }

    static func проверитьКалендарьLinux(_ запись: Запись, _ профиль: ПроверкаКалендарей, _ имена: Set<String>) throws -> Запись {
        guard !имена.isEmpty, Set(профиль.компоненты.keys) == имена,
              имена.allSatisfy({ $0.wholeMatch(of: /[A-Za-z][A-Za-z0-9]*/) != nil }),
              !профиль.моменты.isEmpty, профиль.моменты == Set(профиль.моменты).sorted(),
              профиль.компоненты.values.allSatisfy({ даты in
                  даты.count == профиль.моменты.count && даты.allSatisfy { дата in
                      дата.count == 4 && (1...13).contains(дата[1]) &&
                          (1...31).contains(дата[2]) && (0...1).contains(дата[3])
                  }
              })
        else { throw Отказ("Неверные наблюдения Calendar") }

        func регистрация(_ выражение: String, проверка: Bool = false) -> String {
            let привязка = Привязка(имя: "Foundation.Calendar.init", выражение: "{ " + выражение + " }",
                входы: ["Calendar.Identifier"], выход: "Calendar", метки: ["identifier"], адаптерМожетОтказать: проверка)
            return регистрацияSDK(привязка, ключ: привязка.ключ)
        }
        guard запись.ключ == "Foundation.Calendar.init(identifier:Calendar.Identifier)",
              регистрация("Calendar(identifier: $0)").utf8.elementsEqual(запись.строка.utf8)
        else { throw Отказ("Не подтверждена исходная форма вызова Calendar") }

        let варианты = профиль.компоненты.sorted { $0.key < $1.key }.map { имя, даты in
            "case .\(имя): ожидается = \(даты)"
        }.joined(separator: "; ")
        let код = "let календарь = Calendar(identifier: $0); var проба = календарь; проба.timeZone = .gmt; "
            + "let ожидается: [[Int?]]; switch $0 { \(варианты); @unknown default: throw CocoaError(.featureUnsupported) }; "
            + "let фактические: [[Int?]] = \(профиль.моменты).map { момент in "
            + "let поля = проба.dateComponents([.year, .month, .day, .isLeapMonth], from: Date(timeIntervalSince1970: Double(момент))); "
            + "return [поля.year, поля.month, поля.day, поля.isLeapMonth == true ? 1 : 0] }; "
            + "guard фактические == ожидается else { throw CocoaError(.featureUnsupported) }; return календарь"
        return Запись(ключ: запись.ключ, строка: регистрация(код, проверка: true), импорты: запись.импорты)
    }

    private static let публичныеФормыLinux: [String: (исходная: String, доступная: String)] = {
        var формы = [String: (исходная: String, доступная: String)]()
        func добавить(_ имя: String, _ входы: [String], _ выход: String, метки: [String] = [],
                      _ исходная: String, _ доступная: String, проверка: Bool = false, ожидание: Bool = false,
                      запись: Bool = false, главныйАктор: Bool = false) {
            let исходная = Привязка(имя: "Foundation." + имя, выражение: "{ " + исходная + " }", входы: входы,
                                    выход: выход, метки: метки, изменяет: запись, доступ: запись ? .запись : nil,
                                    ожидает: ожидание, главныйАктор: главныйАктор)
            let доступная = Привязка(имя: исходная.имя, выражение: "{ " + доступная + " }", входы: входы,
                                     выход: выход, метки: метки, изменяет: запись, доступ: исходная.доступ,
                                     ожидает: ожидание, главныйАктор: главныйАктор, адаптерМожетОтказать: проверка)
            let ключ = исходная.ключ
            формы[ключ] = (регистрацияSDK(исходная, ключ: ключ), регистрацияSDK(доступная, ключ: ключ))
        }

        let проверкаПути = "guard !$0.isEmpty else { throw CocoaError(.fileReadInvalidFileName) }; "
        добавить("NSURL.fileURL", ["String"], "URL", метки: ["withPath"],
                 "NSURL.fileURL(withPath: $0)", проверкаПути + "return URL(fileURLWithPath: $0)", проверка: true)
        добавить("NSURL.fileURL", ["String", "Bool"], "URL", метки: ["withPath", "isDirectory"],
                 "NSURL.fileURL(withPath: $0, isDirectory: $1)",
                 проверкаПути + "return URL(fileURLWithPath: $0, isDirectory: $1)", проверка: true)
        добавить("NSURL.fileURL", ["String", "Bool", "URL?"], "URL", метки: ["withPath", "isDirectory", "relativeTo"],
                 "NSURL.fileURL(withPath: $0, isDirectory: $1, relativeTo: $2)",
                 проверкаПути + "return URL(fileURLWithPath: $0, isDirectory: $1, relativeTo: $2)", проверка: true)
        добавить("NSURL.fileURL", ["String", "URL?"], "URL", метки: ["withPath", "relativeTo"],
                 "NSURL.fileURL(withPath: $0, relativeTo: $1)",
                 проверкаПути + "let каталог = NSURL(fileURLWithPath: $0, relativeTo: $1).hasDirectoryPath; "
                     + "return URL(fileURLWithPath: $0, isDirectory: каталог, relativeTo: $1)", проверка: true)
        добавить("NSURL.absoluteURL", ["Data", "URL?"], "URL", метки: ["withDataRepresentation", "relativeTo"],
                 "NSURL.absoluteURL(withDataRepresentation: $0, relativeTo: $1)",
                 "let объект = NSURL(absoluteURLWithDataRepresentation: $0, relativeTo: $1); "
                     + "guard !объект.absoluteString.isEmpty else { throw CocoaError(.coderInvalidValue) }; "
                     + "return объект as URL", проверка: true)
        добавить("NSURL.init", ["String", "Bool"], "NSURL?", метки: ["string", "encodingInvalidCharacters"],
                 "NSURL(string: $0, encodingInvalidCharacters: $1)",
                 "$0.isEmpty ? NSURL(string: $0) : URL(string: $0, encodingInvalidCharacters: $1).map { $0 as NSURL }")
        добавить("NSURLComponents.init", ["String", "Bool"], "NSURLComponents?", метки: ["string", "encodingInvalidCharacters"],
                 "NSURLComponents(string: $0, encodingInvalidCharacters: $1)",
                 "URLComponents(string: $0, encodingInvalidCharacters: $1).map { $0 as NSURLComponents }", главныйАктор: true)
        добавить("NSURLComponents.encodedHost", ["NSURLComponents"], "String?", "$0.encodedHost",
                 "($0 as URLComponents).encodedHost", главныйАктор: true)

        let чтениеХоста = "let имя = части.host; return имя?.utf8.contains(0) == true ? части.encodedHost : имя"
        добавить("NSURLComponents.host", ["NSURLComponents"], "String?", "$0.host",
                 "let части = $0 as URLComponents; " + чтениеХоста, главныйАктор: true)
        добавить("URLComponents.host", ["URLComponents"], "String?", "$0.host", "let части = $0; " + чтениеХоста)
        let проверкаХоста = "if let имя = $1 { guard let адрес = URLComponents(string: \"//\" + имя, encodingInvalidCharacters: false), "
            + "адрес.encodedHost == имя, адрес.user == nil, адрес.password == nil, адрес.port == nil, "
            + "адрес.path.isEmpty, адрес.query == nil, адрес.fragment == nil else { throw CocoaError(.coderInvalidValue) } }; "
        добавить("NSURLComponents.encodedHost", ["NSURLComponents", "String?"], "Void",
                 "$0.encodedHost = $1", проверкаХоста + "$0.percentEncodedHost = $1",
                 проверка: true, запись: true, главныйАктор: true)
        добавить("URLComponents.encodedHost", ["URLComponents", "String?"], "Void",
                 "$0.encodedHost = $1", проверкаХоста + "$0.encodedHost = $1", проверка: true, запись: true)

        добавить("NSDate.addingTimeInterval", ["NSDate", "TimeInterval"], "NSDate",
                 "$0.addingTimeInterval($1)", "$0.addingTimeInterval($1) as NSDate")
        добавить("NSDate.now", [], "Date", "NSDate.now", "Date.now")

        let вSwiftURL = "?.map { $0 as URL }"
        let поиск = "$0.urls(forResourcesWithExtension: $1, subdirectory: $2)"
        добавить("Bundle.urls", ["Bundle", "String?", "String?"], "[URL]?", поиск, поиск + вSwiftURL)
        let локализованныйПоиск = "$0.urls(forResourcesWithExtension: $1, subdirectory: $2, localization: $3)"
        добавить("Bundle.urls", ["Bundle", "String?", "String?", "String?"], "[URL]?",
                 локализованныйПоиск, локализованныйПоиск + вSwiftURL)
        добавить("Bundle.urls", ["String?", "String?", "URL"], "[URL]?", метки: ["forResourcesWithExtension", "subdirectory", "in"],
                 "Bundle.urls(forResourcesWithExtension: $0, subdirectory: $1, in: $2)",
                 "Bundle(url: $2)?.urls(forResourcesWithExtension: $0, subdirectory: $1)" + вSwiftURL)

        func добавитьОжидание(_ имя: String, _ входы: [String], _ выход: String,
                              _ исходныйВызов: String, _ обратныйВызов: String) {
            let имена = ["получатель"] + входы.indices.dropFirst().map { "аргумент\($0)" }
            let захваты = имена.enumerated().map { "\($0.element) = $\($0.offset)" }.joined(separator: ", ")
            let завершение = выход == "Void" ? "продолжение.resume()" : "значение in продолжение.resume(returning: значение)"
            добавить(имя, входы, выход, исходныйВызов,
                     "withCheckedContinuation { [\(захваты)] продолжение in \(обратныйВызов) { \(завершение) } }",
                     ожидание: true)
        }
        добавитьОжидание("URLSession.flush", ["URLSession"], "Void", "$0.flush()", "получатель.flush")
        добавитьОжидание("URLSession.reset", ["URLSession"], "Void", "$0.reset()", "получатель.reset")
        добавитьОжидание("URLCache.cachedResponse", ["URLCache", "URLSessionDataTask"], "CachedURLResponse?",
                         "$0.cachedResponse(for: $1)", "получатель.getCachedResponse(for: аргумент1)")
        let входыХранилища = ["URLCredentialStorage", "URLProtectionSpace", "URLSessionTask"]
        добавитьОжидание("URLCredentialStorage.credentials", входыХранилища, "[String : URLCredential]?",
                         "$0.credentials(for: $1, task: $2)", "получатель.getCredentials(for: аргумент1, task: аргумент2)")
        добавитьОжидание("URLCredentialStorage.defaultCredential", входыХранилища, "URLCredential?",
                         "$0.defaultCredential(for: $1, task: $2)", "получатель.getDefaultCredential(for: аргумент1, task: аргумент2)")
        return формы
    }()

    static func перенестиВызовLinux(_ запись: Запись) throws -> Запись {
        guard let форма = публичныеФормыLinux[запись.ключ], форма.исходная.utf8.elementsEqual(запись.строка.utf8)
        else { throw Отказ("Не подтверждена исходная форма вызова " + запись.ключ) }
        return Запись(ключ: запись.ключ, строка: форма.доступная, импорты: запись.импорты)
    }

    struct ПереносЛокали: Decodable {
        let свойство: String
        let тип: String
    }

    static func перенестиЛокальLinux(_ запись: Запись, _ перенос: ПереносЛокали) throws -> Запись {
        let отказ = Отказ("Не подтверждена форма вызова NSLocale " + запись.ключ)
        let имя: String, входы: [String], исходный: String, публичный: String
        var требуетсяПроверка = false
        let свойство = перенос.свойство
        let тип = перенос.тип
        let ключNSLocale = свойство.wholeMatch(of: /[A-Za-z][A-Za-z0-9_]*/) != nil

        if запись.ключ == "Foundation.NSLocale.autoupdatingCurrent()", тип == "Locale",
           свойство == "Locale.autoupdatingCurrent" {
            имя = "Foundation.NSLocale.autoupdatingCurrent"
            входы = []
            исходный = "NSLocale.autoupdatingCurrent"
            публичный = свойство
        } else if let метод = запись.ключ.wholeMatch(of: /Foundation\.NSLocale\.localizedString\(NSLocale,(for[A-Za-z]+):String\)/),
                  ключNSLocale, тип == (метод.1 == "forLocaleIdentifier" ? "String" : "String?") {
            имя = "Foundation.NSLocale.localizedString"
            входы = ["NSLocale", "String"]
            исходный = "$0.localizedString(\(метод.1): $1)"
            let чтение = "$0.displayName(forKey: .\(свойство), value: $1)"
            публичный = тип == "String" ? чтение + " ?? String()" : чтение
        } else if let getter = запись.ключ.wholeMatch(of: /Foundation\.NSLocale\.([A-Za-z]+)\(NSLocale\)/),
                  ["String", "String?", "Bool"].contains(тип) {
            имя = "Foundation.NSLocale." + getter.1
            входы = ["NSLocale"]
            исходный = "$0." + getter.1
            let чтение: String
            if getter.1 == "collatorIdentifier", тип == "String", свойство == "Locale.collatorIdentifier" {
                чтение = "($0 as Locale).collatorIdentifier"
            } else if ключNSLocale {
                let ожидаемый = тип == "Bool" ? "Bool" : "String"
                чтение = "$0.object(forKey: .\(свойство)) as? \(ожидаемый)"
            } else { throw отказ }
            требуетсяПроверка = тип != "String?"
            публичный = требуетсяПроверка
                ? "guard let значение = \(чтение) else { throw CocoaError(.coderInvalidValue) }; return значение"
                : чтение
        } else { throw отказ }

        func строка(_ выражение: String, проверка: Bool = false) -> String {
            let привязка = Привязка(имя: имя, выражение: "{ " + выражение + " }", входы: входы, выход: тип,
                                    адаптерМожетОтказать: проверка)
            return регистрацияSDK(привязка, ключ: запись.ключ)
        }
        guard строка(исходный).utf8.elementsEqual(запись.строка.utf8) else { throw отказ }
        return Запись(ключ: запись.ключ, строка: строка(публичный, проверка: требуетсяПроверка), импорты: запись.импорты)
    }

    static func перенестиКодировкуLinux(_ запись: Запись, _ свойство: String) throws -> Запись {
        let отказ = Отказ("Не подтверждена форма константы кодировки " + запись.ключ)
        let имя: String
        let тип: String
        let зависимости: [String]
        if let совпадение = запись.ключ.wholeMatch(of: /Foundation\.(NS[A-Za-z0-9]+StringEncoding)\(\) get/),
           свойство.wholeMatch(of: /String\.Encoding\.[A-Za-z][A-Za-z0-9_]*/) != nil {
            имя = "Foundation." + совпадение.1
            тип = "UInt"
            зависимости = []
        } else if запись.ключ == "Foundation.kCFStringEncodingASCII() get", свойство == "CFStringBuiltInEncodings.ASCII" {
            имя = "Foundation.kCFStringEncodingASCII"
            тип = "CoreFoundation.CFStringEncoding"
            зависимости = ["CoreFoundation"]
        } else { throw отказ }

        func строка(_ выражение: String) -> String {
            let привязка = Привязка(имя: имя, выражение: "{ " + выражение + " }", входы: [], выход: тип,
                                    зависимости: зависимости, доступ: .чтение)
            return регистрацияSDK(привязка, ключ: запись.ключ)
        }
        guard строка(имя).utf8.elementsEqual(запись.строка.utf8) else { throw отказ }
        return Запись(ключ: запись.ключ, строка: строка(свойство + ".rawValue"), импорты: запись.импорты)
    }

    static func изолироватьНаГлавномАкторе(_ запись: Запись) throws -> Запись {
        let отказ = Отказ("Неподдерживаемая форма регистрации для изоляции " + запись.ключ)
        var строки = запись.строка.components(separatedBy: "\n")
        let индексы = строки.indices.filter { строки[$0].hasPrefix("        добавить") }
        guard индексы.count == 1, let индекс = индексы.first else { throw отказ }
        let строка = строки[индекс]
        // Регистрация хранит вызов как литерал для перевода и как выражение для рантайма.
        guard let начало = строка.firstMatch(of: #/^(        добавить(?:Изменение|Ожидание)?\("[^\"]+", "[^\"]+", )("(?:[^"\\]|\\.)*"), /#),
              let вызов = try? JSONDecoder().decode(String.self, from: Data(начало.2.utf8)),
              String(reflecting: вызов).utf8.elementsEqual(начало.2.utf8),
              let преобразование = вызов.range(of: " as @Sendable (", options: .backwards) else { throw отказ }
        let оставшееся = строка[начало.range.upperBound...]
        guard оставшееся.utf8.starts(with: вызов.utf8) else { throw отказ }
        var хвост = String(оставшееся.dropFirst(вызов.count))
        guard хвост.hasSuffix(")"), хвост == ")" || хвост.hasPrefix(", "),
              !хвост.contains(", главныйАктор:") else { throw отказ }
        let метки = [", начинаяСMacOS:", ", условиеApple:"]
        let вставка = метки.compactMap { хвост.range(of: $0)?.lowerBound }.min() ?? хвост.index(before: хвост.endIndex)
        хвост.insert(contentsOf: ", главныйАктор: true", at: вставка)
        var изолированный = вызов
        изолированный.replaceSubrange(преобразование, with: " as @MainActor @Sendable (")
        строки[индекс] = "\(начало.1)\(String(reflecting: изолированный)), \(изолированный)\(хвост)"
        return Запись(ключ: запись.ключ, строка: строки.joined(separator: "\n"), импорты: запись.импорты)
    }

    private static func применитьНедоступность(_ запись: Запись, _ недоступные: [String: String]) -> Запись {
        guard недоступные[запись.ключ] != nil else { return запись }
        return недоступная(запись.ключ)
    }

    static func недоступная(_ ключ: String) -> Запись {
        Запись(ключ: ключ, строка: "        добавитьНедоступную(\(String(reflecting: ключ)))", импорты: [])
    }

    // Граф одной платформы может не содержать синтезированные члены и расширения других модулей.
    // Для пробы компилятором берём все регистрации семейств из одного проверенного выпуска.
    static func типыВыпуска(_ корень: URL, _ типы: [String], исключения: Set<String>) throws -> ПереносимыйНабор {
        let имена = Set(типы)
        let точно = "точно:"
        guard !имена.isEmpty, имена.count == типы.count else { throw Отказ("Пустой или повторный тип Foundation") }
        for имя in имена {
            if имя.hasPrefix(точно) {
                let путь = имя.dropFirst(точно.count)
                guard путь.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*/) != nil,
                      !имена.contains(String(путь.prefix { $0 != "." }))
                else { throw Отказ("Неверный или уже включённый владелец Foundation " + имя) }
            } else if имя.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) == nil {
                throw Отказ("Неверное имя типа Foundation " + имя)
            }
        }
        let основа = try foundation(корень, nil)
        var найдены = Set<String>()
        let все = Set(основа.keys.filter { ключ in
            let части = ключ.split(separator: ".", maxSplits: 2)
            guard части.count == 3, части[0] == "Foundation" else { return false }
            let семья = String(части[1])
            if имена.contains(семья) {
                найдены.insert(семья)
                return true
            }
            // Точки в типах аргументов не меняют владельца операции.
            let имя = ключ.dropFirst("Foundation.".count).prefix { $0 != "(" }
            guard let граница = имя.lastIndex(of: ".") else { return false }
            let владелец = точно + имя[..<граница]
            guard имена.contains(владелец) else { return false }
            найдены.insert(владелец)
            return true
        })
        guard найдены == имена, исключения.isSubset(of: все) else { throw Отказ("Неизвестный тип или исключение Foundation") }
        let ключи = все.subtracting(исключения).sorted()
        let код = try ПереносимыйНабор.код(ключи, основа)
        return ПереносимыйНабор(ключи: ключи, sha256: хеш(Data(код.utf8)))
    }

    // Номера строк LLVM относятся к восстановленному файлу целиком, включая пустые строки.
    // Swift меняет порядок сообщений. Выбираем наименьший столбец, при равенстве сравниваем текст.
    static func отказы(_ код: String, _ диагностика: String, модуль: String = "Foundation") throws -> [String: String] {
        try всеОтказы(код, диагностика, модуль: модуль).mapValues { $0[0] }
    }

    static func всеОтказы(_ код: String, _ диагностика: String, модуль: String) throws -> [String: [String]] {
        let строки = код.split(separator: "\n", omittingEmptySubsequences: false)
        var итог = [String: [(Int, String)]]()
        for строка in диагностика.split(whereSeparator: \.isNewline) {
            guard строка.contains("error:") || строка.contains("warning:") else { continue }
            guard let место = строка.wholeMatch(of: /^Проба\.swift:([0-9]+):([1-9][0-9]*): error: (.+)$/),
                  let столбец = Int(место.2), let номер = Int(место.1), (1...строки.count).contains(номер),
                  let запись = строки[номер - 1].firstMatch(of: #/^\s*добавить(?:Изменение|Ожидание)?\("([A-Za-z_][A-Za-z0-9_]*\.[^"]+)",/#),
                  запись.1.hasPrefix(модуль + ".")
            else { throw Отказ("Диагностика вне регистрации " + модуль) }
            let причина = место.3.trimmingCharacters(in: .whitespaces)
            guard !причина.isEmpty else { throw Отказ("Пустая причина отказа") }
            let ключ = String(запись.1)
            итог[ключ, default: []].append((столбец, причина))
        }
        guard !итог.isEmpty else { throw Отказ("Нет отказов типизации") }
        return итог.mapValues { причины in
            var были = Set<String>()
            return причины.sorted(by: <).compactMap { были.insert($0.1).inserted ? $0.1 : nil }
        }
    }

    static func отказыРегистраций(_ файл: URL, _ модуль: String, _ поток: Data) throws -> Data {
        guard let код = String(data: try прочитать(файл), encoding: .utf8),
              let текст = String(data: поток, encoding: .utf8) else { throw Отказ("Нужны исходник и диагностика UTF-8") }
        return try описание(всеОтказы(код, текст, модуль: модуль))
    }

    static func отказыТипов(_ корень: URL, _ файл: URL, _ поток: Data) throws -> Data {
        let код = try восстановитьТипы(корень, файл)
        guard let текст = String(data: поток, encoding: .utf8) else { throw Отказ("Нужна диагностика UTF-8") }
        return try описание(отказы(String(decoding: код, as: UTF8.self), текст))
    }

    static func выпускПоКлючамFoundation(_ корень: URL, ключи: [String]) throws -> ПереносимыйНабор {
        let порядок = ключи.sorted()
        let код = try ПереносимыйНабор.код(порядок, foundation(корень, Set(порядок)))
        return ПереносимыйНабор(ключи: порядок, sha256: хеш(Data(код.utf8)))
    }

    static func выборкаТипов(_ корень: URL, _ типы: [String], _ файл: URL?) throws -> Data {
        let причины = try файл.map { try JSONDecoder().decode([String: String].self, from: прочитать($0)) } ?? [:]
        guard причины.values.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        else { throw Отказ("Нет причины исключения Foundation") }
        let набор = try типыВыпуска(корень, типы, исключения: Set(причины.keys))
        return try описание(набор)
    }

    static func перенести(_ корень: URL, _ mac: URL, _ ubuntu: URL, _ типы: [String]) throws -> Data {
        let а = try кандидатыFoundation(прочитать(mac), модуль: "Foundation", типы: типы)
        let б = try кандидатыFoundation(прочитать(ubuntu), модуль: "FoundationEssentials", типы: типы)
        let основа = try foundation(корень, Set(а.keys).intersection(б.keys))
        let набор = try совпадения(а, б, библиотека: основа)
        for тип in типы.sorted() {
            let префикс = "Foundation." + тип + "."
            let число = набор.ключи.filter { $0.hasPrefix(префикс) }.count
            guard число > 0 else { throw Отказ("Нет совпадений для " + тип) }
            let строка = "\(тип)\t\(а.keys.filter { $0.hasPrefix(префикс) }.count)\t\(б.keys.filter { $0.hasPrefix(префикс) }.count)\t\(число)\n"
            try FileHandle.standardError.write(contentsOf: Data(строка.utf8))
        }
        return try описание(набор)
    }

    fileprivate struct ПотокПроверок {
        struct Вызов: Codable { let id: String; let операция: String; let аргументы: [String: String] }
        struct Ответ: Codable { let id: String; let результат: String }
        let библиотека: [String: String]
        private let кодировщик: JSONEncoder
        private(set) var вход = Data(), ожидание = Data(), номер = 0

        init(_ библиотека: [String: String]) {
            self.библиотека = библиотека
            кодировщик = JSONEncoder()
            кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        }

        mutating func вызов(_ ключ: String, _ аргументы: [String: String], _ ответ: String) throws {
            guard ключ == "освободить-значение" || библиотека[ключ] != nil else { throw Отказ("Нет операции " + ключ) }
            guard номер < 65536 else { throw Отказ("Разделите поток перевода по типам") }
            номер += 1
            let id = "constant\(номер)"
            let строка = try кодировщик.encode(Вызов(id: id, операция: ключ, аргументы: аргументы))
            guard строка.count <= 4096 else { throw Отказ("Слишком длинный запрос " + ключ) }
            вход.append(строка)
            вход.append(10)
            ожидание.append(try кодировщик.encode(Ответ(id: id, результат: ответ)))
            ожидание.append(10)
        }

        mutating func сохранить(_ ключ: String, _ имя: String, _ аргументы: [String: String] = [:]) throws {
            var вход = аргументы
            вход["сохранить"] = имя
            try вызов(ключ, вход, "\"@\(имя)\"")
        }
    }

    // Выводим тип rawValue из точной сигнатуры конструктора. Проверку свойства
    // и доступности выполняет компилятор при сборке дополнения.
    // В интерфейсе CoreMedia 27.3 есть два конструктора. В выпуск вошёл вариант Int32,
    // а свойство объявлено как Darwin.FourCharCode (UInt32). Не преобразуем само число.
    private static let типыЧтения = [
        "CoreMedia.CMFormatDescription.Extensions.Value.MPEG2VideoProfile.init(rawValue:Int32)": "UInt32"
    ]

    // SDK 27.3 arm64. Учитываем модуль регистрации даже у короткого имени.
    // Прямой образец проверяет каждое соответствие присваиванием метатипа.
    private static let целыеИмена: [String: [String: String]] = [
        "AVFAudio": ["Darwin.OSStatus": "Int32"],
        "AVFoundation": ["CoreMedia.CMPersistentTrackID": "Int32"],
        "Accelerate": ["vImage_Flags": "UInt32"],
        "AppKit": ["NSCursor.FrameResizeDirection.Set.RawValue": "Int8",
                   "NSHorizontalDirection.Set.RawValue": "Int8", "NSVerticalDirection.Set.RawValue": "Int8"],
        "AppleArchive": ["ArchiveCompression.RawValue": "UInt32"],
        "ApplicationServices": ["CoreFoundation.CFIndex": "Int"],
        "CFNetwork": ["CoreFoundation.CFOptionFlags": "UInt"],
        "CoreFoundation": ["CFIndex": "Int", "CFOptionFlags": "UInt", "CFStringEncoding": "UInt32"],
        "CoreHID": ["HIDReportID.RawValue": "UInt8"],
        "CoreMIDI": ["MIDIUInteger4": "UInt8", "MIDIUInteger7": "UInt8"],
        "CoreMedia": ["CMAttachmentMode": "UInt32", "CMAudioFormatDescriptionMask": "UInt32", "CMTextDisplayFlags": "UInt32"],
        "CoreText": ["CoreFoundation.CFIndex": "Int", "CoreFoundation.CFOptionFlags": "UInt"],
        "CoreVideo": ["CVOptionFlags": "UInt64", "CVReturn": "Int32", "OSType": "UInt32"],
        "DVDPlayback": ["Darwin.OSStatus": "Int32"],
        "GLKit": ["OpenGL.GLenum": "UInt32", "OpenGL.GLint": "Int32", "OpenGL.GLuint": "UInt32"],
        "GameController": ["CoreFoundation.CFIndex": "Int"],
        "ImageIO": ["Darwin.OSStatus": "Int32"],
        "MediaAccessibility": ["CoreFoundation.CFIndex": "Int"],
        "Security": ["CoreFoundation.CFIndex": "Int", "CoreFoundation.CFOptionFlags": "UInt", "uint16": "UInt16"],
        "Swift": ["JobPriority.RawValue": "UInt8"],
        "SwiftUI": ["SubmitTriggers.RawValue": "Int"],
        "SwiftUICore": ["AccessibilityDirectTouchOptions.RawValue": "UInt"],
        "System": ["CInterop.FileFlags": "UInt32"]
    ]

    private static func типКода(_ имя: String, _ модуль: String) -> String? {
        if имя == "String" { return имя }
        if имя.wholeMatch(of: /U?Int(?:8|16|32|64)?/) != nil { return имя }
        return целыеИмена[модуль]?[имя]
    }

    private struct Код {
        let вход: String
        let тип: String
        let основа: String
        let создать: String
        let необязательный: Bool
        let чтение: Запись
        let новое: Bool
    }

    // В SDK 27.3 этот инициализатор объявлен и компилируется, но вызывает fatalError.
    private static let недоступныеКонструкторы = [
        "Accelerate.vImage.BufferType.init(rawValue:Int)": "SDK требует BufferType.init(bufferTypeCode:model:)"
    ]

    private enum РазборКода {
        case другой
        case нетСвойства
        case недоступен(String)
        case отказ(String)
        case готов(Код)
    }

    private static func разборКодов(_ каталог: [String: Запись], нужны: Set<String>? = nil) throws -> [String: РазборКода] {
        let форма = try Regex(#"([A-Za-z_][A-Za-z0-9_]*)\.(\#(имяТипа))\.init\(rawValue:(\#(имяТипа))\)"#)
        var итог = [String: РазборКода]()
        var встречены = [String: String]()
        for ключ in каталог.keys.sorted() where ключ.contains(".init(rawValue:") {
            if let причина = недоступныеКонструкторы[ключ] {
                итог[ключ] = .недоступен(причина)
                continue
            }
            guard let запись = каталог[ключ], let поля = ключ.wholeMatch(of: форма)?.output,
                  let м = поля[1].substring, let т = поля[2].substring, let ч = поля[3].substring,
                  let основа = типКода(String(ч), String(м)) else {
                итог[ключ] = .другой
                continue
            }
            let тип = String(т), вход = String(ч)
            let имя = "\(м).\(тип).rawValue(\(тип))"
            if let нужны, !нужны.contains(имя) { continue }
            if let первый = встречены.updateValue(ключ, forKey: имя) {
                итог[первый] = .отказ("неоднозначный код " + имя)
                итог[ключ] = итог[первый]
                continue
            }
            let необязательный = запись.строка.contains("добавить(\"\(ключ)\", \"\(тип)?\",")
            if let прежняя = каталог[имя] {
                let результаты = [основа] + (целыеИмена[String(м)] ?? [:]).compactMap { $0.value == основа ? $0.key : nil }
                guard результаты.contains(where: { прежняя.строка.contains("добавить(\"\(имя)\", \"\($0)\",") }),
                      [тип, тип + "?"].contains(where: { запись.строка.contains("добавить(\"\(ключ)\", \"\($0)\",") })
                else { итог[ключ] = .отказ("несовместимая пара " + имя); continue }
                итог[ключ] = .готов(Код(вход: вход, тип: тип, основа: основа, создать: ключ, необязательный: необязательный, чтение: прежняя, новое: false))
                continue
            }
            // В SDK 27.3 RenderLayer имеет init?(rawValue:), но не объявляет само свойство.
            // Сохраняем конструктор в обычном каталоге.
            if ключ == "RealityFoundation.RenderLayer.init(rawValue:String)" {
                итог[ключ] = .нетСвойства
                continue
            }
            let условие = запись.строка.hasPrefix("        #if arch(arm64)\n")
            let результат = [тип, тип + "?"].first { выход in
                let вызов = "{ \(тип)(rawValue: $0) } as @Sendable (\(вход)) -> \(выход)"
                var окончания = [")"]
                if let точка = вход.firstIndex(of: ".") {
                    let зависимость = String(вход[..<точка])
                    if ["Darwin", "CoreMedia", "CoreFoundation", "OpenGL"].contains(зависимость) {
                        окончания.append(", зависимости: [\"\(зависимость)\"])")
                    }
                }
                return окончания.contains { конец in
                    let текст = "        добавить(\"\(ключ)\", \"\(выход)\", \"\(вызов)\", \(вызов)\(конец)"
                    return запись.строка == (условие ? "        #if arch(arm64)\n\(текст)\n        #endif" : текст)
                }
            }
            guard результат != nil else { итог[ключ] = .отказ("неизвестная сигнатура"); continue }
            let выход = типыЧтения[ключ] ?? основа
            let выражение = "{ $0.rawValue } as @Sendable (\(тип)) -> \(выход)"
            let строка = "        добавить(\"\(имя)\", \"\(выход)\", \"\(выражение)\", \(выражение))"
            let новая = Запись(ключ: имя, строка: условие ? "        #if arch(arm64)\n\(строка)\n        #endif" : строка,
                               импорты: запись.импорты)
            итог[ключ] = .готов(Код(вход: вход, тип: тип, основа: основа, создать: ключ, необязательный: необязательный, чтение: новая, новое: true))
        }
        return итог
    }

    private static func доступныеКоды(_ каталог: [String: Запись], нужны: Set<String>? = nil) throws -> [Код] {
        try разборКодов(каталог, нужны: нужны).sorted { $0.key < $1.key }.compactMap { ключ, итог in
            switch итог {
            case .другой, .нетСвойства, .недоступен: return nil
            case .отказ(let причина): throw Отказ(ключ + " — " + причина)
            case .готов(let код): return код
            }
        }
    }

    static func остатокКодов(_ каталог: [String: Запись]) throws -> [String: String] {
        try разборКодов(каталог).mapValues { итог in
            switch итог {
            case .другой: return "другая сигнатура"
            case .нетСвойства: return "нет свойства rawValue в SDK 27.3"
            case .недоступен(let причина): return "недоступен — " + причина
            case .отказ(let причина): return "отказ — " + причина
            case .готов(let код): return код.новое ? "выводится" : "уже есть"
            }
        }
    }

    private static func каталогКодов(_ корень: URL) throws -> [String: Запись] {
        let цель = "цели/arm64-apple-macos27.3.txt"
        let пути = try Манифест(корень).текст(цель).split(separator: "\n")
        let модули = Set(пути.filter { $0.hasSuffix(".swift") && $0.contains("/") && !$0.hasPrefix("цели/") }
            .map { String($0.prefix { $0 != "/" }) })
        guard !модули.isEmpty else { throw Отказ("Нет модулей") }
        return try выбранные(корень, модули, nil)
    }

    static func остатокКодов(_ корень: URL) throws -> Data {
        try описание(остатокКодов(каталогКодов(корень)))
    }

    // Отказы остаются в карте выпуска. Только однозначно выведенные свойства
    // входят в дополнение. Сохраняем собственный порядок конструкторов модуля.
    private static func новыеКоды(_ каталог: [String: Запись]) throws -> [Код] {
        try разборКодов(каталог).sorted { $0.key < $1.key }.compactMap { _, итог in
            guard case .готов(let код) = итог, код.новое else { return nil }
            return код
        }
    }

    static func файлыКодов(_ корень: URL) throws -> [String: String] {
        let профиль = корень.deletingLastPathComponent().appendingPathComponent("недоступные-символы-macOS.json")
        let причины = try JSONDecoder().decode([String: String].self, from: прочитать(профиль))
        let записи = try новыеКоды(каталогКодов(корень)).filter { причины[$0.создать] == nil }
        let группы = Dictionary(grouping: записи, by: { $0.чтение.модуль })
        guard !группы.isEmpty else { throw Отказ("Нет чтений SDK") }
        var файлы = [String: String]()
        var имена: Set<String> = ["кодыsdk.swift"]
        var вызовы = [меткаПривязок, "#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)",
                      "extension КаталогAPI {", "    @available(macOS 27.3, *)",
                      "    mutating func подключитьКодыSDK() {"]
        for модуль in группы.keys.sorted() {
            let имя = "Коды" + модуль + ".swift"
            let записи = группы[модуль]!.map(\.чтение)
            let метод = "подключитьКоды" + модуль
            guard имена.insert(имя.lowercased()).inserted else { throw Отказ("Повтор файла " + имя) }
            let импорты = Set(записи.flatMap(\.импорты))
            файлы[имя] = часть(метод, импорты.sorted(), записи, выпуск: true)
            вызовы.append("        \(метод)()")
        }
        файлы["КодыSDK.swift"] = (вызовы + ["    }", "}", "#endif", ""]).joined(separator: "\n")
        return файлы
    }

    // Состав обеих групп проверяем до первой записи. Устаревшие файлы сохраняем
    // для явного решения, иначе SwiftPM продолжит компилировать их вместе с новыми.
    static func изменённыеЧасти(_ новые: [String: Data], _ старые: [String: Data]) throws -> [String] {
        let лишние = Set(старые.keys).subtracting(новые.keys).sorted()
        guard лишние.isEmpty else { throw Отказ("Лишние исходники: " + лишние.joined(separator: ", ")) }
        guard !новые.isEmpty, Set(новые.keys.map { $0.lowercased() }).count == новые.count
        else { throw Отказ("Пустой набор или повтор имени исходника") }
        let начало = (меткаПривязок + "\n").utf8
        for (имя, текст) in новые {
            guard имя.wholeMatch(of: /(?:Коды)?[A-Za-z_][A-Za-z0-9_]*\.swift/) != nil,
                  текст.starts(with: начало), старые[имя]?.starts(with: начало) != false
            else { throw Отказ("Проверьте имя и метку исходника " + имя) }
        }
        return новые.keys.filter { новые[$0] != старые[$0] }.sorted()
    }

    static func обновитьЧасти(_ приложение: URL, запись: Bool) throws -> Int {
        let фм = FileManager.default
        let база = приложение.appendingPathComponent("Привязки/Библиотеки")
        let группы = [
            ("macOS/Sources/ИсполнениеОператора", "Коды", try файлыКодов(база)),
            ("Привязки/Коды/Образец", "", try образецКодов(база))
        ]
        var план: [(URL, Data?, Data)] = []
        for (путь, префикс, тексты) in группы {
            let папка = приложение.appendingPathComponent(путь).standardizedFileURL
            guard папка.resolvingSymlinksInPath().path == папка.path,
                  тексты.keys.allSatisfy({ $0.hasPrefix(префикс) })
            else { throw Отказ("Проверьте каталог исходников " + путь) }
            var старые = [String: Data]()
            for имя in try фм.contentsOfDirectory(atPath: папка.path)
                where имя.hasPrefix(префикс) && имя.hasSuffix(".swift") {
                let файл = папка.appendingPathComponent(имя)
                let свойства = try фм.attributesOfItem(atPath: файл.path)
                guard свойства[.type] as? FileAttributeType == .typeRegular
                else { throw Отказ("Ожидался обычный файл " + имя) }
                старые[имя] = try Data(contentsOf: файл)
            }
            let новые = тексты.mapValues { Data($0.utf8) }
            for имя in try изменённыеЧасти(новые, старые) {
                план.append((папка.appendingPathComponent(имя), старые[имя], новые[имя]!))
            }
        }
        if !запись && !план.isEmpty {
            throw Отказ("Требуют обновления: " + план.map { $0.0.lastPathComponent }.joined(separator: ", "))
        }
        for (файл, старое, новое) in план {
            if let старое {
                guard try Data(contentsOf: файл) == старое else { throw Отказ("Изменился " + файл.lastPathComponent) }
                try новое.write(to: файл, options: .atomic)
            } else {
                try новое.write(to: файл, options: .withoutOverwriting)
            }
        }
        return план.count
    }

    private struct ПримерКода {
        let код: Код
        let свойство: String?
        var результат: String { типыЧтения[код.создать] ?? код.основа }
    }

    private static func примерыКодов(_ каталог: [String: Запись]) throws -> [ПримерКода] {
        let группы = Dictionary(grouping: try доступныеКоды(каталог), by: { $0.чтение.модуль })
        let модули = Dictionary(grouping: каталог.values, by: \.модуль)
        var итог = [ПримерКода]()
        for модуль in группы.keys.sorted() {
            let коды = группы[модуль]!
            let строки = Dictionary(uniqueKeysWithValues: модули[модуль]!.map { ($0.ключ, $0.строка) })
            let свойства = try группыКонстант(строки, модуль, коды.map(\.тип))
            for код in коды {
                итог.append(ПримерКода(код: код, свойство: свойства[код.тип]?.min()))
            }
        }
        return итог
    }

    // Прямое обращение к SDK. У программы нет каталога, декодера запросов и переводчика FUMA.
    static func образецКодов(_ корень: URL) throws -> [String: String] {
        let группы = Dictionary(grouping: try примерыКодов(каталогКодов(корень)), by: { $0.код.чтение.модуль })
        var файлы = [String: String]()
        var основа = [меткаПривязок, """
        import Foundation

        func подобрать<T: FixedWidthInteger, U: FixedWidthInteger>(_ создать: (T) -> U?) -> String? {
            for n in [1, 0, 2, 3, -1, 4, 8, 16, 32, 64, 128, 256, 512, 1024] {
                if let x = T(exactly: n), let y = создать(x), String(y) == String(x) { return String(y) }
            }
            return nil
        }

        func подобрать(_ создать: (String) -> String?) -> String? {
            for x in ["@!a/Ё🙂\\n\\"\\\\", "4:2:0", "I0000000000000001", "FUMA", "1", ""] {
                if let y = создать(x), y.utf8.elementsEqual(x.utf8) { return y }
            }
            return nil
        }

        var значения = [String: String]()
        """]
        for модуль in группы.keys.sorted() {
            let примеры = группы[модуль]!
            let импорты = Set(примеры.flatMap { $0.код.чтение.импорты }).sorted()
            var строки = [меткаПривязок] + импорты + ["", "@MainActor func пример\(модуль)(_ значения: inout [String: String]) {"]
            for (имя, число) in (целыеИмена[модуль] ?? [:]).sorted(by: { $0.key < $1.key }) {
                строки.append("    let _: \(число).Type = \(имя).self")
            }
            for пример in примеры {
                let код = пример.код
                let слева = "    значения[\"\(код.создать)\"] = "
                if let ключ = пример.свойство {
                    let выражение = ключ.dropFirst(модуль.count + 1).dropLast(2)
                    строки.append(слева + "String(\(выражение).rawValue as \(пример.результат))")
                } else {
                    let знак = код.необязательный ? "?" : ""
                    строки.append(слева + "подобрать { (n: \(код.основа)) -> \(пример.результат)? in \(код.тип)(rawValue: n)\(знак).rawValue }")
                }
            }
            файлы[модуль + ".swift"] = (строки + ["}", ""]).joined(separator: "\n")
            основа.append("пример\(модуль)(&значения)")
        }
        let количество = группы.values.reduce(0) { $0 + $1.count }
        основа += ["guard значения.count == \(количество) else {",
                   "    try FileHandle.standardError.write(contentsOf: Data(\"Неполный образец SDK\\n\".utf8))",
                   "    exit(2)",
                   "}",
                   "let кодировщик = JSONEncoder()",
                   "кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]",
                   "try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(значения) + Data([10]))", ""]
        guard файлы["main.swift"] == nil else { throw Отказ("Повтор main.swift") }
        файлы["main.swift"] = основа.joined(separator: "\n")
        return файлы
    }

    static func проверкаКодов(_ корень: URL, _ значения: [String: String]) throws -> (вход: Data, ожидание: Data) {
        let каталог = try каталогКодов(корень)
        let примеры = try примерыКодов(каталог)
        guard значения.count == примеры.count else { throw Отказ("Неполный или избыточный набор значений SDK") }
        var библиотека = каталог.mapValues(\.строка)
        for пример in примеры { библиотека[пример.код.чтение.ключ] = пример.код.чтение.строка }
        var поток = ПотокПроверок(библиотека)
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.withoutEscapingSlashes]
        for пример in примеры {
            let код = пример.код
            guard let значение = значения[код.создать] else { throw Отказ("Нет кода SDK " + код.создать) }
            let литерал: String
            if код.основа == "String" {
                // Внутреннее значение — JSON. Кавычки отличают строку от ссылки @a.
                литерал = String(decoding: try кодировщик.encode(значение), as: UTF8.self)
            } else {
                guard целое(значение, код.основа), целое(значение, пример.результат)
                else { throw Отказ("Нужен представимый код SDK " + код.создать) }
                литерал = значение
            }
            if let ключ = пример.свойство {
                try поток.сохранить(ключ, "a")
                try поток.вызов(код.чтение.ключ, ["1": "@a"], литерал)
                try поток.вызов("освободить-значение", ["имя": "a"], "true")
            }
            try поток.сохранить(код.создать, "a", ["1": литерал])
            try поток.вызов(код.чтение.ключ, ["1": код.необязательный ? "@!a" : "@a"], литерал)
            try поток.вызов("освободить-значение", ["имя": "a"], "true")
        }
        return (поток.вход, поток.ожидание)
    }

    private static func целое(_ текст: String, _ тип: String) -> Bool {
        func точно<T: FixedWidthInteger>(_ т: T.Type) -> Bool {
            guard let число = T(текст) else { return false }
            return String(число) == текст
        }
        switch тип {
        case "Int": return точно(Int.self)
        case "Int8": return точно(Int8.self)
        case "Int16": return точно(Int16.self)
        case "Int32": return точно(Int32.self)
        case "Int64": return точно(Int64.self)
        case "UInt": return точно(UInt.self)
        case "UInt8": return точно(UInt8.self)
        case "UInt16": return точно(UInt16.self)
        case "UInt32": return точно(UInt32.self)
        case "UInt64": return точно(UInt64.self)
        default: return false
        }
    }

    static func коды(_ корень: URL, _ модуль: String, _ примеры: [String: String]) throws
        -> (код: String, вход: Data, ожидание: Data, охват: Data) {
        struct Строка: Encodable {
            let конструктор: String
            let чтение: String
            let добавлено: Bool
            let значений: Int
            let чисел: Int
            let входКонструктора: String?
        }
        let каталог = try выбранные(корень, [модуль], nil)
        let все = try доступныеКоды(каталог)
        // Исходная серия с именованными значениями охватывает явные целые сигнатуры.
        // Образец всего выпуска проверяет также строки и псевдонимы.
        let коды = все.filter { $0.основа != "String" && $0.вход == $0.основа }
        if let иной = коды.first(where: { (типыЧтения[$0.создать] ?? $0.основа) != $0.основа }) {
            throw Отказ("Для обратного хода нужен конструктор с типом свойства " + иной.чтение.ключ)
        }
        let новые = все.filter(\.новое).map(\.чтение)
        guard !новые.isEmpty else { throw Отказ("Нет новых свойств " + модуль) }
        let код = часть("подключитьКоды" + модуль, Set(новые.flatMap(\.импорты)).sorted(), новые, выпуск: true)
        var библиотека = каталог.mapValues(\.строка)
        for запись in новые { библиотека[запись.ключ] = запись.строка }
        var поток = ПотокПроверок(библиотека)
        var остаток = примеры
        var охват = [Строка]()
        let свойства = try группыКонстант(библиотека, модуль, коды.map(\.тип))
        for код in коды {
            let чтение = код.чтение.ключ
            let различны = "\(модуль).\(код.тип).!=(\(код.тип),\(код.тип))"
            let ключи = (свойства[код.тип] ?? []).sorted()
            let до = остаток.count
            for ключ in ключи {
                try поток.сохранить(ключ, "a")
                if let эталон = остаток.removeValue(forKey: ключ) {
                    guard целое(эталон, код.основа) else { throw Отказ("Неверное число " + ключ) }
                    try поток.вызов(чтение, ["1": "@a"], эталон)
                }
                try поток.сохранить(чтение, "n", ["1": "@a"])
                try поток.сохранить(код.создать, "b", ["1": "@n"])
                try поток.вызов(различны, ["1": "@a", "2": код.необязательный ? "@!b" : "@b"], "false")
                for имя in ["b", "n", "a"] { try поток.вызов("освободить-значение", ["имя": имя], "true") }
            }
            // Для необязательного результата нужен явно известный допустимый код.
            let число = остаток.removeValue(forKey: код.создать) ?? (ключи.isEmpty && !код.необязательный ? "0" : nil)
            if let число {
                guard целое(число, код.основа) else { throw Отказ("Неверный вход " + код.создать) }
                try поток.сохранить(код.создать, "a", ["1": число])
                try поток.вызов(чтение, ["1": код.необязательный ? "@!a" : "@a"], число)
                try поток.вызов("освободить-значение", ["имя": "a"], "true")
            }
            охват.append(Строка(конструктор: код.создать, чтение: чтение, добавлено: код.новое,
                                 значений: ключи.count, чисел: до - остаток.count, входКонструктора: число))
        }
        guard остаток.isEmpty else { throw Отказ("Нет примера в потоке " + остаток.keys.sorted().joined(separator: ", ")) }
        return (код, поток.вход, поток.ожидание, try описание(охват))
    }

    // Исходная пара создана коды(). Сохраняем её номера и точные строки.
    static func отобратьКоды(_ вход: Data, _ ожидание: Data, _ исключения: Set<String>) throws -> (Data, Data) {
        let запросы = вход.split(separator: 10, omittingEmptySubsequences: false)
        let ответы = ожидание.split(separator: 10, omittingEmptySubsequences: false)
        let удалить = "освободить-значение"
        guard запросы.count > 1, запросы.count == ответы.count, запросы.last?.isEmpty == true,
              ответы.last?.isEmpty == true, !исключения.contains(удалить)
        else { throw Отказ("Нужна согласованная пара потоков кодов") }
        let декодер = JSONDecoder()
        var остаток = исключения, начало = 0, пропуск = false
        var а = Data(), б = Data()
        for i in 0..<(запросы.count - 1) {
            guard let запрос = try? декодер.decode(ПотокПроверок.Вызов.self, from: запросы[i]),
                  let ответ = try? декодер.decode(ПотокПроверок.Ответ.self, from: ответы[i]),
                  запрос.id == "constant\(i + 1)", ответ.id == запрос.id,
                  (запрос.аргументы["сохранить"] == "a") == (начало == i)
            else { throw Отказ("Нарушена пара в строке \(i + 1)") }
            if исключения.contains(запрос.операция) {
                остаток.remove(запрос.операция)
                пропуск = true
            }
            if запрос.операция == удалить && запрос.аргументы["имя"] == "a" {
                if !пропуск {
                    а.append(вход[запросы[начало].startIndex...запросы[i].endIndex])
                    б.append(ожидание[ответы[начало].startIndex...ответы[i].endIndex])
                }
                начало = i + 1
                пропуск = false
            }
        }
        guard начало == запросы.count - 1, остаток.isEmpty else { throw Отказ("Незавершённая пара или лишние исключения") }
        return (а, б)
    }

    private static func группыКонстант(_ библиотека: [String: String], _ модуль: String, _ типы: [String]) throws
        -> [String: [String]] {
        let образец = try Regex(имяТипа)
        let выбор = Set(типы)
        guard !типы.isEmpty, выбор.count == типы.count, типы.allSatisfy({ $0.wholeMatch(of: образец) != nil })
        else { throw Отказ("Нужны разные имена типов " + модуль) }
        var группы = [String: [String]]()
        let начало = модуль + "."
        for (ключ, строка) in библиотека where ключ.hasPrefix(начало) && ключ.hasSuffix("()") {
            let имя = ключ.dropFirst(начало.count).dropLast(2)
            guard let точка = имя.lastIndex(of: ".") else { continue }
            let тип = String(имя[..<точка])
            let поле = имя[имя.index(after: точка)...]
            guard выбор.contains(тип), поле.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) != nil,
                  строка.contains("добавить(\"\(ключ)\", \"\(тип)\", \"{ \(тип).\(поле) } as ") else { continue }
            группы[тип, default: []].append(ключ)
        }
        return группы
    }

    private static func константы(_ библиотека: [String: String], _ модуль: String, _ типы: [String]) throws
        -> [(тип: String, ключи: [String])] {
        let группы = try группыКонстант(библиотека, модуль, типы)
        return try типы.sorted().map { тип in
            guard let ключи = группы[тип] else { throw Отказ("Нет значений собственного типа " + тип) }
            return (тип, ключи.sorted())
        }
    }

    // Вложенный фрагмент прежнего потока дат оставляет ссылки для последующих команд.
    static func проверкиКонстант(_ корень: URL, _ типы: [String]) throws -> (вход: Data, ожидание: Data) {
        let библиотека = try foundation(корень, nil)
        var поток = ПотокПроверок(библиотека)
        for (тип, ключи) in try константы(библиотека, "Foundation", типы) {
            let начало = "Foundation." + тип + "."
            let ссылка = "@constant\(поток.номер + 1)"
            for ключ in ключи {
                try поток.сохранить(ключ, "constant\(поток.номер + 1)")
            }
            let пара = ["1": ссылка, "2": ссылка]
            try поток.вызов(начало + "==(\(тип),\(тип))", пара, "true")
            try поток.вызов(начало + "!=(\(тип),\(тип))", пара, "false")
            try поток.сохранить(начало + "hashValue(\(тип))", "constant\(поток.номер + 1)", ["1": ссылка])
        }
        return (поток.вход, поток.ожидание)
    }

    struct Различие: Decodable {
        let тип: String
        let первое: String
        let второе: String
        let идентификаторы: [String]?

        fileprivate func добавить(_ модуль: String, _ группы: [(тип: String, ключи: [String])],
                      в поток: inout ПотокПроверок) throws {
            let начало = модуль + "." + тип + "."
            let а = начало + первое + "()"
            let б = начало + второе + "()"
            guard а != б, let ключи = группы.first(where: { $0.тип == тип })?.ключи,
                  ключи.contains(а), ключи.contains(б) else { throw Отказ("Нужны два разных свойства выбранного типа") }
            try поток.сохранить(а, "a")
            try поток.сохранить(б, "b")
            let пара = ["1": "@a", "2": "@b"]
            try поток.вызов(начало + "==(\(тип),\(тип))", пара, "false")
            try поток.вызов(начало + "!=(\(тип),\(тип))", пара, "true")
            if let коды = идентификаторы {
                guard коды.count == 2 else { throw Отказ("Нужны два ожидаемых идентификатора") }
                let кодировщик = JSONEncoder()
                кодировщик.outputFormatting = [.withoutEscapingSlashes]
                for (имя, код) in zip(["a", "b"], коды) {
                    let ответ = String(decoding: try кодировщик.encode(код), as: UTF8.self)
                    try поток.вызов(начало + "identifier(\(тип))", ["1": "@" + имя], ответ)
                }
            }
            for имя in ["b", "a"] { try поток.вызов("освободить-значение", ["имя": имя], "true") }
        }
    }

    // Выбирать только стабильные свойства с рефлексивным равенством.
    // Хеши равных значений сравниваются внутри одного исполнения.
    static func сверкаЗначений(_ корень: URL, _ модуль: String, _ типы: [String],
                               различие: Различие? = nil) throws -> (вход: Data, ожидание: Data) {
        var библиотека = try регистрацииМодуля(корень, модуль, nil)
        let равны = "Swift.Int.==(Int,Int)"
        if модуль != "Swift" {
            библиотека[равны] = try регистрацииМодуля(корень, "Swift", [равны])[равны]
        }
        var поток = ПотокПроверок(библиотека)
        let группы = try константы(библиотека, модуль, типы)
        for (тип, ключи) in группы {
            let начало = модуль + "." + тип + "."
            let получить = начало + "identifier(\(тип))"
            let создать = начало + "init(String)"
            let обратимо = библиотека[получить]?.contains("добавить(\"\(получить)\", \"String\",") == true
                && библиотека[создать]?.contains("добавить(\"\(создать)\", \"\(тип)\",") == true
            for ключ in ключи {
                try поток.сохранить(ключ, "a")
                if обратимо {
                    try поток.сохранить(получить, "id", ["1": "@a"])
                    try поток.сохранить(создать, "b", ["1": "@id"])
                    try поток.вызов("освободить-значение", ["имя": "id"], "true")
                } else {
                    try поток.сохранить(ключ, "b")
                }
                let пара = ["1": "@a", "2": "@b"]
                try поток.вызов(начало + "==(\(тип),\(тип))", пара, "true")
                try поток.вызов(начало + "!=(\(тип),\(тип))", пара, "false")
                try поток.сохранить(начало + "hashValue(\(тип))", "ha", ["1": "@a"])
                try поток.сохранить(начало + "hashValue(\(тип))", "hb", ["1": "@b"])
                try поток.вызов(равны, ["1": "@ha", "2": "@hb"], "true")
                for имя in ["hb", "ha", "b", "a"] {
                    try поток.вызов("освободить-значение", ["имя": имя], "true")
                }
            }
        }
        try различие?.добавить(модуль, группы, в: &поток)
        return (поток.вход, поток.ожидание)
    }

    static func описание<T: Encodable>(_ значение: T) throws -> Data {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try кодировщик.encode(значение) + Data([10])
    }

    private static let имяТипа = #"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*"#

    private static func регистрацияКоллекции(_ операция: String, _ тип: String, _ выражение: String) -> String {
        "        добавить(\"\(операция)\", \"\(тип)\", \(String(reflecting: выражение)), \(выражение), импорт: \"Foundation\")"
    }

    private static func исходникКоллекции(_ имя: String, _ строки: Set<String>) -> String {
        ([меткаПривязок, "import Foundation", "", "extension КаталогAPI {",
          "    @available(macOS 27.3, *)", "    mutating func подключить\(имя)Foundation() {"]
            + строки.sorted() + ["    }", "}", ""]).joined(separator: "\n")
    }

    // Обе коллекции собираются из массивов ссылок по проверенным сигнатурам.
    static func множества(_ ключи: [String]) throws -> String {
        let образец = try Regex(#"(?:^|[^A-Za-z0-9_.])(?:Swift\.)?Set<(\#(имяТипа))>"#)
        var строки = Set<String>()
        for ключ in ключи {
            for совпадение in ключ.matches(of: образец) {
                guard let элемент = совпадение.output[1].substring else { throw Отказ("Нет типа элемента множества") }
                let тип = "Set<\(элемент)>"
                let выражение = "{ Set($0) } as @Sendable ([\(элемент)]) -> \(тип)"
                строки.insert(регистрацияКоллекции("FUMA.Set.fromArray([\(элемент)])", тип, выражение))
            }
        }
        guard !строки.isEmpty else { throw Отказ("В выборке нет множеств с именованными элементами") }
        return исходникКоллекции("Множества", строки)
    }

    static func словари(_ ключи: [String]) throws -> String {
        let образец = try Regex(#"\[(\#(имяТипа)) *: *(\#(имяТипа))\]"#)
        var строки = Set<String>()
        for ключ in ключи {
            for пара in ключ.matches(of: образец) {
                guard let к = пара.output[1].substring, let з = пара.output[2].substring
                else { throw Отказ("Нет типов словаря") }
                let операция = "FUMA.Dictionary.fromArrays([\(к)],[\(з)]) throws"
                let тип = "[\(к) : \(з)]"
                // zip обрезает лишние элементы, а uniqueKeysWithValues аварийно завершает процесс при повторе.
                let выражение = #"{ keys, values in guard keys.count == values.count else { throw NSError(domain: "FUMA.Dictionary", code: 1) }; var result = \#(тип)(); for (key, value) in zip(keys, values) { guard result.updateValue(value, forKey: key) == nil else { throw NSError(domain: "FUMA.Dictionary", code: 2) } }; return result } as @Sendable ([\#(к)], [\#(з)]) throws -> \#(тип)"#
                строки.insert(регистрацияКоллекции(операция, тип, выражение))
            }
        }
        guard !строки.isEmpty else { throw Отказ("В выборке нет словарей с именованными типами") }
        return исходникКоллекции("Словари", строки)
    }

    static func коллекцииТипов(_ корень: URL, _ файл: URL, _ собрать: ([String]) throws -> String) throws -> Data {
        let код = try восстановитьТипы(корень, файл)
        let записи = try ПроверкаSDK.регистрации(String(decoding: код, as: UTF8.self), "Foundation")
        return Data(try собрать(записи.map(\.ключ)).utf8)
    }

    static func восстановитьТипы(_ корень: URL, _ файл: URL) throws -> Data {
        let набор = try JSONDecoder().decode(ПереносимыйНабор.self, from: прочитать(файл))
        return Data(try набор.восстановить(foundation(корень, Set(набор.ключи))).utf8)
    }

    private struct Манифест {
        let каталог: URL
        let сумма: String
        var суммы = [String: String]()

        init(_ каталог: URL) throws {
            self.каталог = каталог
            let данные = try прочитать(каталог.appendingPathComponent("SHA256SUMS"))
            сумма = хеш(данные)
            for строка in String(decoding: данные, as: UTF8.self).split(separator: "\n") {
                let поля = строка.components(separatedBy: "  ")
                guard поля.count == 2, суммы.updateValue(поля[0], forKey: поля[1]) == nil
                else { throw Отказ("Повреждён манифест") }
            }
        }

        func данные(_ имя: String) throws -> Data {
            let данные = try прочитать(каталог.appendingPathComponent(имя))
            guard суммы[имя] == хеш(данные) else { throw Отказ("Неверная сумма " + имя) }
            return данные
        }

        func текст(_ имя: String) throws -> String {
            guard let код = try String(data: данные(имя), encoding: .utf8) else { throw Отказ("Повреждён " + имя) }
            return код
        }
    }

    static func числоПомеченных(_ имена: [String], прочитать: (String) throws -> Data) throws -> Int {
        let метка = (меткаПривязок + "\n").utf8
        var число = 0
        for имя in имена {
            let данные = try прочитать(имя)
            if имя.hasSuffix(".swift") {
                guard данные.starts(with: метка) else { throw Отказ("Неверная метка " + имя) }
                число += 1
            }
        }
        return число
    }

    static func сверитьЦели(_ файлы: Set<String>, каталоги: Set<String>) throws {
        func имена(_ суффикс: String) -> Set<String> {
            Set(файлы.filter { $0.hasPrefix("цели/") && $0.hasSuffix(суффикс) }
                .map { String($0.dropFirst("цели/".count).dropLast(суффикс.count)) })
        }
        let списки = имена(".txt")
        guard !списки.isEmpty, списки == имена(".swift") else { throw Отказ("Неполный список точек входа SDK") }
        let пропуски = списки.subtracting(каталоги)
        guard пропуски.isEmpty else { throw Отказ("Отсутствуют выпуски: " + пропуски.sorted().joined(separator: ", ")) }
    }

    static func проверитьМетки(_ корень: URL) throws -> (общие: Int, восстановленные: Int) {
        let каталог = корень.appendingPathComponent("Библиотеки")
        let общий = try Манифест(каталог)
        let имена = try FileManager.default.subpathsOfDirectory(atPath: каталог.path)
            .filter { $0.hasSuffix(".swift") || $0.hasSuffix(".txt") }
        guard Set(имена) == Set(общий.суммы.keys), имена.contains("Основа.swift") else {
            throw Отказ("Состав общей библиотеки расходится с манифестом")
        }
        let число = try числоПомеченных(имена.sorted(), прочитать: общий.данные)
        let цели = try FileManager.default.contentsOfDirectory(atPath: корень.path).filter { $0.hasPrefix("arm64-apple-") }
        try сверитьЦели(Set(общий.суммы.keys), каталоги: Set(цели))
        var восстановленные = 0
        for цель in цели.sorted() {
            if let файлы = try исходники(корень.appendingPathComponent(цель)) {
                восстановленные += try числоПомеченных(файлы.keys.sorted()) { файлы[$0]! }
            }
        }
        return (число, восстановленные)
    }

    // В карте хранятся только номера исходных частей. Их порядок задаёт список цели.
    static func восстановить(_ выпуск: URL, создатьКарту: Bool, прежнийВыпуск: URL? = nil) throws
        -> (карта: String, файлы: [String: Data]) {
        let цель = выпуск.lastPathComponent
        let общий = try Манифест(выпуск.deletingLastPathComponent().appendingPathComponent("Библиотеки"))
        let старый = try Манифест(выпуск)
        let прежниеФайлы: [String: Data]?
        if let прежнийВыпуск {
            guard создатьКарту, прежнийВыпуск.lastPathComponent == цель,
                  try Манифест(прежнийВыпуск).сумма == старый.сумма,
                  let файлы = try исходники(прежнийВыпуск) else {
                throw Отказ("Нужен прежний компактный выпуск той же цели и с тем же манифестом")
            }
            прежниеФайлы = файлы
        } else {
            прежниеФайлы = nil
        }
        let заголовок = "1\t\(цель)\t\(старый.сумма)\t\(общий.сумма)\n"
        let число = старый.суммы.count - 2
        guard число > 0 else { throw Отказ("Нет частей") }
        let имена = (0..<число).map { "модуль-\($0).swift" }
        guard Set(старый.суммы.keys) == Set(имена + ["ПривязкиAPI.swift", "охват.tsv"]) else {
            throw Отказ("Изменился состав основного выпуска")
        }
        let пути = try общий.текст("цели/" + цель + ".txt").split(separator: "\n").map(String.init)
        guard пути.prefix(2).elementsEqual(["Основа.swift", "цели/" + цель + ".swift"]),
              пути.count > 2, Set(пути).count == пути.count else { throw Отказ("Список цели") }
        let основа = try общий.текст(пути[0])
        _ = try общий.текст(пути[1])
        var все = [Запись]()
        for путь in пути.dropFirst(2) {
            guard путь.wholeMatch(of: #/[A-Za-z_][A-Za-z0-9_]*/б[0-9a-f]{24}\.swift/#) != nil
            else { throw Отказ("Путь части библиотеки") }
            все += try ПроверкаSDK.регистрации(общий.текст(путь), путь)
        }
        let карта: String
        if создатьКарту {
            var адреса = [String: Int]()
            for (i, имя) in имена.enumerated() {
                let текст = try прежниеФайлы?[имя].map { String(decoding: $0, as: UTF8.self) } ?? старый.текст(имя)
                for запись in try ПроверкаSDK.регистрации(текст, имя) {
                    guard адреса.updateValue(i, forKey: запись.ключ) == nil else { throw Отказ("Повтор ключа") }
                }
            }
            let номера = try все.map { запись in
                guard let номер = адреса.removeValue(forKey: запись.ключ) else { throw Отказ(запись.ключ) }
                return номер
            }
            guard адреса.isEmpty else { throw Отказ("Потеря ключей") }
            карта = заголовок + упаковать(номера)
        } else {
            карта = String(decoding: try прочитать(выпуск.appendingPathComponent("библиотека.tsv")), as: UTF8.self)
            guard карта.hasPrefix(заголовок) else { throw Отказ("Изменились манифесты " + цель) }
        }
        let номера = try номера(String(карта.dropFirst(заголовок.count)), частей: число, записей: все.count)
        var части = Array(repeating: [Запись](), count: число)
        for (номер, запись) in zip(номера, все) { части[номер].append(запись) }
        let вызовы = (0..<число).map { "        модуль\($0)()\n" }.joined()
        let основная = основа + "extension КаталогAPI {\n    mutating func заполнить() {\n" + вызовы + "    }\n}\n"
        var файлы = ["ПривязкиAPI.swift": Data(основная.utf8), "охват.tsv": Data(try старый.текст("охват.tsv").utf8)]
        for (i, записи) in части.enumerated() {
            let импорты = записи[0].импорты
            guard записи.allSatisfy({ $0.импорты == импорты }) else { throw Отказ(имена[i]) }
            let код = часть("модуль\(i)", импорты, записи.sorted { $0.ключ < $1.ключ })
            файлы[имена[i]] = Data(код.utf8)
        }
        for (имя, данные) in файлы {
            guard хеш(данные) == старый.суммы[имя] else { throw Отказ("Не восстановлен " + имя) }
            if создатьКарту, try (прежниеФайлы?[имя] ?? прочитать(выпуск.appendingPathComponent(имя))) != данные {
                throw Отказ("Различается исходный файл " + имя)
            }
        }
        return (карта, файлы)
    }

    func выпустить(_ каталог: URL) throws {
        let фс = FileManager.default
        guard let основа, каталог.path == каталог.resolvingSymlinksInPath().path else {
            throw Отказ("Неизвестная основа или подмена пути библиотеки")
        }
        let набор = ПроверкаSDK.сМанифестом(try файлы(основа: основа))
        let файлы = набор.keys.filter { $0 != "SHA256SUMS" }.sorted() + ["SHA256SUMS"]
        let папки = Set(файлы.compactMap { путь -> String? in
            guard let граница = путь.firstIndex(of: "/") else { return nil }
            return String(путь[..<граница])
        })
        if !фс.fileExists(atPath: каталог.path) {
            try фс.createDirectory(at: каталог, withIntermediateDirectories: false)
            for имя in папки.sorted() {
                try фс.createDirectory(at: каталог.appendingPathComponent(имя), withIntermediateDirectories: false)
            }
            for путь in файлы {
                try набор[путь]!.write(to: каталог.appendingPathComponent(путь), options: .withoutOverwriting)
            }
        }
        guard Set(try фс.subpathsOfDirectory(atPath: каталог.path)) == Set(файлы).union(папки) else {
            throw Отказ("Изменён состав библиотеки")
        }
        for путь in файлы {
            let адрес = каталог.appendingPathComponent(путь)
            guard адрес.path == адрес.resolvingSymlinksInPath().path,
                  try адрес.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true,
                  try Data(contentsOf: адрес) == набор[путь] else { throw Отказ("Изменён " + путь) }
        }
        print("Вариантов \(цели.count), файлов \(файлы.count).")
    }
}
