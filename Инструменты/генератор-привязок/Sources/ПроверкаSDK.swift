import Foundation

/// Квитанция доверенного локального запуска. Записывается после отчёта модуля.
struct ТочкаSIL {
    private let контекст: String
    private let вход: String

    static func хэш(_ данные: Data) -> String {
        ХешSDK.байты(данные).map { String(format: "%02x", $0) }.joined()
    }

    init(контекст: String, вход: Data) {
        self.контекст = контекст
        self.вход = Self.хэш(вход)
    }

    private func квитанция(_ данные: Data) throws -> Data {
        try документJSON(["контекст": контекст, "вход": вход, "отчёт": Self.хэш(данные)])
    }

    func закрепить(_ файл: URL, _ данные: Data) throws {
        try квитанция(данные).write(to: файл.appendingPathExtension("sil"), options: .atomic)
    }

    func прочитать(_ файл: URL) throws -> Data? {
        let путь = файл.appendingPathExtension("sil")
        guard FileManager.default.fileExists(atPath: путь.path) else { return nil }
        let данные = try Data(contentsOf: файл)
        guard try Data(contentsOf: путь) == квитанция(данные) else {
            throw Отказ("Не совпала контрольная точка " + файл.lastPathComponent)
        }
        return данные
    }

    static func версияSwift(_ выход: URL, swiftc: URL? = nil) throws -> Data {
        let процесс = Process()
        процесс.executableURL = swiftc ?? URL(fileURLWithPath: "/usr/bin/xcrun")
        процесс.arguments = (swiftc == nil ? ["swiftc"] : []) + ["--version"]
        настроитьКомпилятор(процесс, выход)
        let канал = Pipe()
        процесс.standardOutput = канал
        процесс.standardError = канал
        try процесс.run()
        let данные = канал.fileHandleForReading.readDataToEndOfFile()
        процесс.waitUntilExit()
        guard процесс.terminationReason == .exit, процесс.terminationStatus == 0, !данные.isEmpty else {
            throw Отказ("Не определена версия Swift")
        }
        return данные
    }
}

extension ПроверкаSDK {
    /// Выборка из доверенного исходного кода. Суммы проверяют целостность, не авторство.
    static func изВыпуска(_ выпуск: URL, ключи: Set<String>) throws -> String {
        исходник(try выбрать(выпуск, ключи: ключи))
    }

    struct Регистрация: Hashable {
        let ключ: String
        let строка: String
        let импорты: [String]

        var модуль: String { String(ключ.prefix { $0 != "." }) }

        static func == (а: Self, б: Self) -> Bool {
            а.ключ.utf8.elementsEqual(б.ключ.utf8) && а.строка.utf8.elementsEqual(б.строка.utf8)
                && а.импорты.elementsEqual(б.импорты, by: { $0.utf8.elementsEqual($1.utf8) })
        }
    }

    struct Библиотеки {
        var основа: String?
        private(set) var цели = [Регистрация: [String]]()
        private var имена = Set<String>()

        mutating func включить(_ цель: String, _ записи: [Регистрация]) throws {
            guard !имена.contains(цель), цель.wholeMatch(of: /[A-Za-z0-9_][A-Za-z0-9_.-]*/) != nil,
                  !записи.isEmpty else { throw Отказ("Неверная цель библиотеки " + цель) }
            var ключи = Set<String>(), модули = Set<String>()
            for запись in записи {
                guard ключи.insert(запись.ключ).inserted, запись.ключ.contains(".") else {
                    throw Отказ("Повтор или неверный ключ " + запись.ключ)
                }
                модули.insert(запись.модуль)
            }
            for модуль in модули where модуль.wholeMatch(of: /[A-Za-z_][A-Za-z0-9_]*/) == nil {
                throw Отказ("Имя модуля " + модуль)
            }
            имена.insert(цель)
            for запись in записи { цели[запись, default: []].append(цель) }
        }

        func таблица() -> String {
            var группы = [String: (число: Int, байты: Int)]()
            for (запись, список) in цели {
                let группа = запись.модуль + "\t" + список.sorted().joined(separator: ",")
                группы[группа, default: (0, 0)].число += 1
                группы[группа]!.байты += запись.строка.utf8.count + 1
            }
            var строки = ["модуль\tцели\tрегистраций\tбайтов"]
            for группа in группы.keys.sorted() {
                let сумма = группы[группа]!
                строки.append("\(группа)\t\(сумма.число)\t\(сумма.байты)")
            }
            return строки.joined(separator: "\n")
        }
    }

    static func библиотеки(_ выпуски: [URL]) throws -> Библиотеки {
        guard выпуски.count > 1 else { throw Отказ("Нужны два и более выпуска") }
        var результат = Библиотеки()
        for выпуск in выпуски.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            try областьВременныхОбъектов {
                let все = try выбрать(выпуск, ключи: nil)
                if let основа = результат.основа, !основа.utf8.elementsEqual(все.основа.utf8) {
                    throw Отказ("Различается основа " + выпуск.lastPathComponent)
                }
                результат.основа = все.основа
                try результат.включить(выпуск.lastPathComponent, все.записи)
            }
        }
        return результат
    }

    private struct Выборка {
        let основа: String
        var записи: [Регистрация]
    }

    static func общие(_ выпуски: [URL], ключи: Set<String>) throws -> String {
        guard выпуски.count >= 2,
              Set(выпуски.map { $0.resolvingSymlinksInPath().path }).count == выпуски.count else {
            throw Отказ("Нужны разные выпуски SDK")
        }
        var первая = try выбрать(выпуски[0], ключи: ключи)
        первая.записи.sort { $0.ключ < $1.ключ }
        for выпуск in выпуски.dropFirst() {
            try областьВременныхОбъектов {
                let другая = try выбрать(выпуск, ключи: ключи)
                guard первая.основа.utf8.elementsEqual(другая.основа.utf8) else {
                    throw Отказ("Различается основа каталога " + выпуск.lastPathComponent)
                }
                let записи = Dictionary(uniqueKeysWithValues: другая.записи.map { ($0.ключ, $0) })
                for запись in первая.записи {
                    guard let пара = записи[запись.ключ], запись.импорты == пара.импорты,
                          запись.строка.utf8.elementsEqual(пара.строка.utf8) else {
                        throw Отказ("Различается " + запись.ключ + " в " + выпуск.lastPathComponent)
                    }
                }
            }
        }
        return исходник(первая)
    }

    private static let началоКаталога = "extension КаталогAPI {\n    mutating func заполнить() {\n"

    private static func выбрать(_ выпуск: URL, ключи: Set<String>?) throws -> Выборка {
        let выпуск = try частиВыпуска(выпуск, ключи: ключи)
        return Выборка(основа: выпуск.основа, записи: выпуск.части.flatMap { $0 })
    }

    static func частиВыпуска(_ выпуск: URL, ключи: Set<String>? = nil) throws
        -> (основа: String, охват: String, части: [[Регистрация]]) {
        guard ключи?.isEmpty != true else { throw Отказ("Пустая выборка") }
        let библиотека = try Библиотеки.исходники(выпуск)
        func читать(_ имя: String) throws -> Data {
            if let данные = библиотека?[имя] { return данные }
            let файл = выпуск.appendingPathComponent(имя)
            guard файл.path == файл.resolvingSymlinksInPath().path,
                  try файл.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true
            else { throw Отказ(имя) }
            return try Data(contentsOf: файл)
        }
        let список = try читать("SHA256SUMS")
        guard let суммы = String(data: список, encoding: .utf8) else { throw Отказ("SHA256SUMS") }
        var хэши = [String:String]()
        for строка in суммы.split(separator: "\n") {
            let поля = строка.components(separatedBy: "  ")
            guard поля.count == 2, хэши.updateValue(поля[0], forKey: поля[1]) == nil
            else { throw Отказ("Повреждён список сумм") }
        }
        let число = хэши.count - 2
        guard число > 0 else { throw Отказ("Пустой выпуск") }
        let имена = (0..<число).map { "модуль-\($0).swift" }
        let состав = Set(имена + ["ПривязкиAPI.swift", "охват.tsv"])
        let файлы = try библиотека.map { Set($0.keys) } ?? Set(FileManager.default.contentsOfDirectory(atPath: выпуск.path))
        guard Set(хэши.keys) == состав, файлы.subtracting(["README.md", "SHA256SUMS"]) == состав
        else { throw Отказ("Неверный состав выпуска") }
        func проверить(_ имя: String) throws -> String {
            let данные = try читать(имя)
            let хэш = ХешSDK.байты(данные).map { String(format: "%02x", $0) }.joined()
            guard хэш == хэши[имя], let код = String(data: данные, encoding: .utf8),
                  имя == "охват.tsv" || код.hasPrefix(меткаПривязок + "\n")
            else { throw Отказ("Изменён файл " + имя) }
            return код
        }
        let охват = try проверить("охват.tsv")
        let основа = try проверить("ПривязкиAPI.swift")
        let начало = началоКаталога
        let хвост = начало + (0..<число).map { "        модуль\($0)()\n" }.joined() + "    }\n}\n"
        guard основа.hasSuffix(хвост) else { throw Отказ("Неизвестный формат каталога") }
        var осталось = ключи ?? [], части = [[Регистрация]]()
        for имя in имена {
            let часть = try регистрации(проверить(имя), имя, ключи)
            if ключи != nil {
                for запись in часть where осталось.remove(запись.ключ) == nil {
                    throw Отказ("Повтор " + запись.ключ)
                }
            }
            части.append(часть)
        }
        guard осталось.isEmpty else { throw Отказ("В выпуске нет " + осталось.sorted()[0]) }
        return (String(основа.dropLast(хвост.count)), охват, части)
    }

    static func регистрации(_ код: String, _ имя: String, _ ключи: Set<String>? = nil) throws -> [Регистрация] {
        var записи = [Регистрация]()
        let строки = код.split(separator: "\n")
        let импорты = строки.filter { $0.hasPrefix("import ") }.map(String.init)
        var условие: Substring?
        for строка in строки {
            if строка == "        #if arch(arm64)", условие == nil {
                условие = строка
                continue
            }
            if строка == "        #endif", условие != nil {
                условие = nil
                continue
            }
            guard строка.hasPrefix("        добавить") else {
                let текст = строка.drop(while: { $0.isWhitespace })
                guard условие == nil, !текст.hasPrefix("#"), !текст.hasPrefix("@available"),
                      !текст.hasPrefix("if #available") else { throw Отказ("Неизвестное условие " + имя) }
                continue
            }
            let поля = строка.split(separator: "\"", maxSplits: 2)
            guard поля.count == 3 else { throw Отказ("Неизвестная регистрация") }
            let ключ = String(поля[1])
            if let ключи, !ключи.contains(ключ) { continue }
            let вызов = условие.map { "\($0)\n\(строка)\n        #endif" } ?? String(строка)
            записи.append(Регистрация(ключ: ключ, строка: вызов, импорты: импорты))
        }
        guard условие == nil else { throw Отказ("Незакрытое условие " + имя) }
        return записи
    }

    private static func исходник(_ выборка: Выборка) -> String {
        let вызовы = выборка.записи.map(\.строка)
        let импорты = Set(выборка.записи.flatMap(\.импорты))
        let части = Array(stride(from: 0, to: вызовы.count, by: 48))
        var код = [выборка.основа] + импорты.sorted() + [String(началоКаталога.dropLast())]
        код += части.map { "        выбор\($0)()" }
        код.append("    }")
        for i in части {
            код.append("    private mutating func выбор\(i)() {")
            код.append(contentsOf: вызовы[i..<min(i+48,вызовы.count)])
            код.append("    }")
        }
        return (код + ["}", ""]).joined(separator: "\n")
    }

    /// Собирает полные пространства имён из доверенного выпуска macOS 27.3.
    static func подключение(_ выпуск: URL, выбор: [String: [Int]]) throws -> String {
        guard !выбор.isEmpty else { throw Отказ("Пустой выбор SDK") }
        let суммы = try String(contentsOf: выпуск.appendingPathComponent("SHA256SUMS"), encoding: .utf8)
        let библиотека = try Библиотеки.исходники(выпуск)
        func прочитать(_ имя: String) throws -> String {
            let данные = try библиотека?[имя] ?? Data(contentsOf: выпуск.appendingPathComponent(имя))
            let хэш = ХешSDK.байты(данные).map { String(format: "%02x", $0) }.joined()
            let строки = суммы.split(separator: "\n").filter { $0.hasSuffix("  " + имя) }
            guard строки == [Substring(хэш + "  " + имя)], let код = String(data: данные, encoding: .utf8)
            else { throw Отказ("Неверная сумма " + имя) }
            return код
        }
        let отчёт = try прочитать("охват.tsv").split(separator: "\n")
        var импорты = Set<String>(), ключи = Set<String>(), вызовы = [String]()
        for модуль in выбор.keys.sorted() {
            let строки = отчёт.filter { $0.hasPrefix(модуль + "\t") }
            guard строки.count == 1,
                  let поле = строки[0].split(separator: "\t").dropFirst().first,
                  let всего = Int(поле), всего > 0 else { throw Отказ(модуль) }
            let начало = вызовы.count
            for i in выбор[модуль]!.sorted() {
                let код = try прочитать("модуль-\(i).swift")
                guard код.hasPrefix(меткаПривязок + "\n"),
                      код.contains("mutating func модуль\(i)()") else { throw Отказ(модуль) }
                let до = вызовы.count
                for строка in код.split(separator: "\n") {
                    if строка.hasPrefix("import ") { импорты.insert(String(строка)) }
                    guard строка.hasPrefix("        добавить"),
                          let имя = строка.split(separator: "\"", maxSplits: 2).dropFirst().first,
                          имя.hasPrefix(модуль + ".") else { continue }
                    guard ключи.insert(String(имя)).inserted else { throw Отказ("Повтор " + имя) }
                    вызовы.append(String(строка))
                }
                guard вызовы.count > до else { throw Отказ("Пустая часть \(i)") }
            }
            guard вызовы.count - начало == всего else { throw Отказ("Неполный выпуск " + модуль) }
        }
        let части = Array(stride(from: 0, to: вызовы.count, by: 48))
        var код = [меткаПривязок, "#if compiler(>=6.4) && canImport(AccessoryAccess)"] + импорты.sorted()
        код += ["@available(macOS 27.3, *)", "extension КаталогAPI {", "    mutating func подключитьВыпускSDK() {"]
        код += части.map { "        выпуск\($0)()" }
        код.append("    }")
        for i in части {
            код.append("    private mutating func выпуск\(i)() {")
            код.append(contentsOf: вызовы[i..<min(i+48,вызовы.count)])
            код.append("    }")
        }
        return (код + ["}", "#endif", ""]).joined(separator: "\n")
    }

    static func подключитьMetal(_ выпуск: URL, _ выход: URL) throws {
        let суммы = try String(contentsOf: выпуск.appendingPathComponent("SHA256SUMS"), encoding: .utf8)
        var файлы: [(URL, Data)] = []
        let библиотека = try Библиотеки.исходники(выпуск)
        for (i,n) in [(513,3179),(514,2)] {
            let имя = "модуль-\(i).swift"
            let байты = try библиотека?[имя] ?? Data(contentsOf: выпуск.appendingPathComponent(имя))
            let хэш = ХешSDK.байты(байты).map { String(format: "%02x", $0) }.joined()
            guard суммы.split(separator: "\n").contains(Substring(хэш + "  " + имя)),
                  let код = String(data: байты, encoding: .utf8),
                  код.hasPrefix(меткаПривязок + "\n"),
                  код.components(separatedBy: "extension КаталогAPI {").count == 2,
                  код.contains("mutating func модуль\(i)()") else { throw Отказ(имя) }
            let вызовы = код.split(separator: "\n").filter { $0.hasPrefix("        добавить") }
            guard вызовы.count == n, вызовы.allSatisfy({ $0.contains("(\"Metal.") }) else { throw Отказ(имя) }
            let тело = код.dropFirst(меткаПривязок.count + 1)
                .replacingOccurrences(of: "extension КаталогAPI {", with: "@available(macOS 27.3, *)\nextension КаталогAPI {")
            let исходник = меткаПривязок + "\n#if compiler(>=6.4) && canImport(AccessoryAccess)\n" + тело + "#endif\n"
            файлы.append((выход.appendingPathComponent("Metal\(i).swift"), Data(исходник.utf8)))
        }
        for (путь, данные) in файлы { try данные.write(to: путь, options: .atomic) }
    }
}

private extension СписокПривязок {
    init(_ список: Self, ключи: Set<String>) {
        модуль = список.модуль
        привязки = список.привязки.filter { ключи.contains($0.ключ) }
    }
}

enum ПроверкаSDK {
    struct Исход: Codable {
        let статус: String
        var причина: String?
    }

    /// Индексы в диагностике относятся к текущей попытке.
    static func пакет(_ ключи: [String], проверить: ([String]) throws -> (Int32, [Int: String])) throws -> [String: Исход] {
        var части = ключи.isEmpty ? [] : [ключи]
        var делений = 16
        var итоги: [String: Исход] = [:]
        while let остаток = части.popLast() {
            let (код, диагностика) = try проверить(остаток)
            if код == 1, диагностика.count == 1, диагностика[-1]?.hasPrefix("<unknown>:0: error: ") == true,
               остаток.count > 1, делений > 0 {
                делений -= 1
                let середина = остаток.count / 2
                части.append(Array(остаток[середина...]))
                части.append(Array(остаток[..<середина]))
                continue
            }
            var ошибки = диагностика
            if ошибки[-1]?.hasSuffix("[#AddPreconcurrencyImport]") == true, ошибки.count > 1 {
                // Импорт остаётся строгим. Успех возможен лишь при чистой перепроверке.
                ошибки.removeValue(forKey: -1)
            }
            if код == 0 && ошибки.isEmpty {
                for ключ in остаток { итоги[ключ] = Исход(статус: "проверено") }
                continue
            }
            guard код == 0 || код == 1, !ошибки.isEmpty, ошибки.keys.allSatisfy(остаток.indices.contains) else {
                for ключ in остаток {
                    итоги[ключ] = Исход(статус: "неизвестно", причина: "Код \(код). \(ошибки[-1] ?? "Нет адресной диагностики")")
                }
                continue
            }
            var повтор: [String] = []
            for (индекс, ключ) in остаток.enumerated() {
                if let причина = ошибки[индекс] {
                    итоги[ключ] = Исход(статус: "отклонено", причина: причина)
                } else { повтор.append(ключ) }
            }
            if !повтор.isEmpty { части.append(повтор) }
        }
        return итоги
    }

    private struct Кандидат: Codable {
        var вызов: String
        let граф: String
        var исход: Исход?
        var безИзоляции: Исход?
        var зависимости: [String]?
        var специализация: Специализация?
        var запись: Привязка?

        enum CodingKeys: CodingKey { case вызов, граф, исход, безИзоляции, зависимости, специализация }
    }

    static func прочитатьКлючи(_ путь: String) throws -> Set<String> {
        let данные = try Data(contentsOf: URL(fileURLWithPath: путь))
        let список = try JSONDecoder().decode([String].self, from: данные)
        let ключи = Set(список)
        guard !ключи.isEmpty, ключи.count == список.count else { throw Отказ("Пустая выборка или повтор ключа") }
        return ключи
    }

    private static func собрать(_ корень: URL, _ реестр: РеестрSDK, _ выбор: Set<String>, версия: ПлатформаApple,
                                план: [String: [Специализация]]?, ключи: Set<String>?, толькоНаследуемые: Bool,
                                исключить: (ОтсевСпециализации) -> Void) throws -> [String: Кандидат] {
        var остаток = план ?? [:]
        var набор: [String: Кандидат] = [:]
        for модуль in реестр.модули where выбор.isEmpty || выбор.contains(модуль.имя) {
            for (файл, число) in модуль.графы.sorted(by: { $0.key < $1.key }) {
                let путь = (модуль.каталог ?? модуль.имя) + "/" + файл
                let запросы = остаток.removeValue(forKey: путь)
                if план != nil && запросы == nil { continue }
                let адрес = корень.appendingPathComponent(путь).resolvingSymlinksInPath()
                guard адрес.pathComponents.starts(with: корень.pathComponents),
                      адрес.pathComponents.count == корень.pathComponents.count + 2,
                      файл.hasSuffix(".symbols.json") else { throw Отказ("Путь графа") }
                let записи = try областьВременныхОбъектов {
                    try кандидатыГрафа(Data(contentsOf: адрес, options: .mappedIfSafe), количество: число,
                                       версия: версия, специализации: запросы, толькоНаследуемые: толькоНаследуемые,
                                       ключи: ключи, исключить: исключить)
                }
                for запись in записи {
                    let ключ = запись.ключ
                    if let ключи, !ключи.contains(ключ) { continue }
                    if let прежняя = набор[ключ] {
                        if прежняя.вызов != запись.вызов {
                            набор[ключ]?.исход = Исход(статус: "коллизия", причина: путь)
                        }
                    } else {
                        набор[ключ] = Кандидат(вызов: запись.вызов, граф: путь,
                                              зависимости: запись.зависимости.isEmpty ? nil : запись.зависимости,
                                              специализация: запись.специализация, запись: запись)
                    }
                }
            }
        }
        guard остаток.isEmpty else { throw Отказ("Граф специализации отсутствует в реестре") }
        if let ключи, let пропуск = ключи.subtracting(набор.keys).min() {
            throw Отказ("Не найден ключ " + пропуск)
        }
        return набор
    }

    static func часть(_ списки: [СписокПривязок], ожидания: [String: String], номер: Int) throws -> String {
        try проверитьЧасть(списки, ожидания: ожидания, номер: номер)
        return try сгенерировать(списки, номер: номер)
    }

    private static func проверитьЧасть(_ списки: [СписокПривязок], ожидания: [String: String], номер: Int) throws {
        let записи = списки.flatMap(\.привязки)
        guard номер >= 0 else { throw Отказ("Недопустимый номер части \(номер)") }
        guard !записи.isEmpty else { throw Отказ("Часть \(номер): нет выражений") }
        var ключи = Set<String>()
        for запись in записи {
            guard ключи.insert(запись.ключ).inserted else {
                throw Отказ("Часть \(номер): повтор ключа \(запись.ключ)")
            }
            guard let проверенное = ожидания[запись.ключ] else {
                throw Отказ("Часть \(номер): ключ отсутствует в отчёте: \(запись.ключ)")
            }
            guard проверенное == запись.вызов else {
                throw Отказ("Часть \(номер): изменилось выражение для \(запись.ключ)")
            }
        }
        if let пропуск = ожидания.keys.filter({ !ключи.contains($0) }).min() {
            throw Отказ("Часть \(номер): не воспроизведён ключ \(пропуск)")
        }
    }

    private struct План {
        let выход: URL
        let таблица: Data
        let группы: [[СписокПривязок]]

        var записи: Set<Привязка> {
            Set(группы.joined().lazy.flatMap(\.привязки))
        }

        func выбрать(_ ключи: Set<String>) -> [[СписокПривязок]] {
            группы.map { группа in
                группа.map { СписокПривязок($0, ключи: ключи) }.filter { !$0.привязки.isEmpty }
            }.filter { !$0.isEmpty }
        }

        func завершить(_ группы: [[СписокПривязок]], общие: [Data] = []) throws -> [String: Data] {
            let номера = Array(0..<(общие.count + группы.count))
            var файлы = ["охват.tsv": таблица, "ПривязкиAPI.swift": Data(try сгенерировать([], части: номера).utf8)]
            for номер in номера {
                файлы["модуль-\(номер).swift"] = номер < общие.count ? общие[номер]
                    : Data(try сгенерировать(группы[номер - общие.count], номер: номер).utf8)
            }
            return файлы
        }
    }

    static func выпуститьПару(_ пути: [String], обновление: (номер: Int, хеш: String)? = nil) throws {
        guard пути.count == 9,
              URL(fileURLWithPath: пути[3]).standardizedFileURL.path.lowercased()
                != URL(fileURLWithPath: пути[7]).standardizedFileURL.path.lowercased() else {
            throw Отказ("Нужны два разных выпуска, для каждого укажите графы, SIL, каталог выпуска и специализации")
        }
        let а = try подготовить(["--выпустить-sdk"] + пути[1...4])
        let б = try подготовить(["--выпустить-sdk"] + пути[5...8])
        // Сравниваем полные записи, включая импорт, изоляцию и специализацию.
        let записиА = а.записи, записиБ = б.записи
        let ключи = Set(записиА.intersection(записиБ).map(\.ключ))
        let общие = try а.выбрать(ключи).enumerated().map { номер, группа in
            Data(try сгенерировать(группа, номер: номер).utf8)
        }
        let первый = try а.завершить(а.выбрать(Set(записиА.map(\.ключ)).subtracting(ключи)), общие: общие)
        let второй = try б.завершить(б.выбрать(Set(записиБ.map(\.ключ)).subtracting(ключи)), общие: общие)
        if let обновление {
            guard общие.indices.contains(обновление.номер) else { throw Отказ("Нет такой общей части") }
            let имя = "модуль-\(обновление.номер).swift"
            let пара = [(а.выход, первый), (б.выход, второй)]
            let изменения = try пара.map { каталог, данные in
                let состав = Set(try FileManager.default.contentsOfDirectory(atPath: каталог.path))
                return try замена(имя, обновление.хеш, данные, состав.subtracting(["README.md"])) { файл in
                    let путь = каталог.appendingPathComponent(файл)
                    guard путь.path == путь.resolvingSymlinksInPath().path else { throw Отказ("Подмена " + файл) }
                    return try Data(contentsOf: путь)
                }
            }
            // Обе проверки завершены. При прерывании манифест обнаружит неполный выпуск.
            for файл in [имя, "SHA256SUMS"] {
                for (индекс, выпуск) in пара.enumerated() {
                    try изменения[индекс][файл]!.write(to: выпуск.0.appendingPathComponent(файл), options: .atomic)
                }
            }
        }
        try записатьВыпуск(а.выход, первый)
        try записатьВыпуск(б.выход, второй)
        print("Общих операций \(ключи.count), частей \(общие.count). Всего \(записиА.count) и \(записиБ.count).")
    }

    struct ДельтаРегистраций: Encodable {
        var совпало = 0
        var изменены = [String]()
        var толькоВБиблиотеке = [String]()
        var толькоВСборке = [String]()
    }

    static func дельтаРегистраций(_ старые: [Регистрация], _ новые: [Регистрация]) throws -> ДельтаРегистраций {
        func индекс(_ список: [Регистрация]) throws -> [String: Регистрация] {
            try Dictionary(список.map { ($0.ключ, $0) }, uniquingKeysWith: { а, _ in
                throw Отказ("Повтор регистрации " + а.ключ)
            })
        }
        let а = try индекс(старые), б = try индекс(новые)
        var итог = ДельтаРегистраций()
        for ключ in Set(а.keys).union(б.keys).sorted() {
            if а[ключ] == nil { итог.толькоВСборке.append(ключ) }
            else if б[ключ] == nil { итог.толькоВБиблиотеке.append(ключ) }
            else if а[ключ] == б[ключ] { итог.совпало += 1 }
            else { итог.изменены.append(ключ) }
        }
        return итог
    }

    /// Повторно строим Swift из проверенных карточек в памяти. Сравниваем
    /// регистрации, поскольку номера частей зависят от состава всего выпуска.
    static func сверитьСборку(_ графы: String, _ проверка: String, _ каталог: String,
                              _ цель: String, _ модули: [String]) throws -> ДельтаРегистраций {
        _ = try ПлатформаApple(цель)
        let выбор = Set(модули)
        guard !выбор.isEmpty, выбор.count == модули.count else { throw Отказ("Нужен точный список модулей") }
        let план = try подготовить(["--собрать-sdk", графы, проверка, проверка])
        let охват = String(decoding: план.таблица, as: UTF8.self).split(separator: "\n").dropFirst()
        let проверены = Set(охват.map { String($0.prefix { $0 != "\t" }) })
        guard проверены == выбор else { throw Отказ("Список модулей не совпал с отчётом SIL") }
        let реестр = try JSONDecoder().decode(РеестрSDK.self, from: Data(contentsOf:
            URL(fileURLWithPath: графы).appendingPathComponent("реестр.json")))
        guard try ПлатформаApple(реестр.цель).sdk == ПлатформаApple(цель).sdk,
              реестр.цель.split(separator: "-").first == цель.split(separator: "-").first
        else { throw Отказ("Разные платформы, среды или архитектуры сборки") }
        let построено = try план.завершить(план.группы)
        var новые = [Регистрация]()
        for (имя, данные) in построено where имя.hasPrefix("модуль-") && имя.hasSuffix(".swift") {
            новые += try регистрации(String(decoding: данные, as: UTF8.self), имя)
        }
        guard Set(новые.map(\.модуль)).isSubset(of: выбор) else { throw Отказ("Лишний модуль сборки") }
        let корень = URL(fileURLWithPath: каталог).resolvingSymlinksInPath()
        let список = корень.appendingPathComponent("цели/" + цель + ".txt")
        let пути = try String(contentsOf: список, encoding: .utf8).split(separator: "\n")
        var старые = [Регистрация]()
        for путь in пути {
            let части = путь.split(separator: "/", omittingEmptySubsequences: false)
            guard части.count == 2, выбор.contains(String(части[0])) else { continue }
            let файл = корень.appendingPathComponent(String(путь))
            guard !части.contains(".."), файл.path == файл.resolvingSymlinksInPath().path,
                  файл.pathExtension == "swift" else { throw Отказ("Путь исходника библиотеки") }
            старые += try регистрации(String(contentsOf: файл, encoding: .utf8), String(путь))
        }
        return try дельтаРегистраций(старые, новые)
    }

    static func охватМодуля(_ имя: String, _ данные: Data, принято: Int) throws -> Data {
        let строки = String(decoding: данные, as: UTF8.self).split(separator: "\n")
        let выбранные = строки.dropFirst().filter { $0.hasPrefix(имя + "\t") }
        guard имя.wholeMatch(of: /[A-Za-z_][A-Za-z_0-9]*/) != nil,
              принято > 0, let заголовок = строки.first, выбранные.count == 1,
              let строка = выбранные.first, let число = строка.split(separator: "\t").dropFirst().first,
              Int(число) == принято
        else { throw Отказ("Нет согласованного охвата модуля " + имя) }
        return Data((заголовок + "\n" + строка + "\n").utf8)
    }

    /// Дополнение сохраняет все принятые записи модуля из одного отчёта SIL.
    /// Сначала воспроизводим карточки по графам тем же способом, что и для сверки.
    static func выпуститьМодуль(_ пути: [String]) throws {
        guard пути.count == 4 else { throw Отказ("Укажите графы, отчёт SIL и имя модуля") }
        let имя = пути[3]
        let отчёт = URL(fileURLWithPath: пути[2])
        guard try Data(contentsOf: отчёт.appendingPathComponent("стадия.txt")) == Data((Компилятор.стадия + "\n").utf8)
        else { throw Отказ("Для дополнения нужен отчёт Swift SIL") }
        let данные = try Data(contentsOf: отчёт.appendingPathComponent("реестр.json"))
        let цель = try JSONDecoder().decode(РеестрSDK.self, from: данные).цель
        _ = try ПлатформаApple(цель)
        let план = try подготовить(["--собрать-sdk", пути[1], пути[2], пути[2]])
        let ключи = Set(план.записи.map(\.ключ).filter { $0.hasPrefix(имя + ".") })
        let таблица = try охватМодуля(имя, план.таблица, принято: ключи.count)
        let фм = FileManager.default
        let корень = URL(fileURLWithPath: фм.currentDirectoryPath, isDirectory: true).resolvingSymlinksInPath()
        let база = корень.appendingPathComponent("Приложения/FUMA/Привязки")
        let каталог = база.appendingPathComponent(имя)
        let выход = каталог.appendingPathComponent(цель)
        guard фм.fileExists(atPath: корень.appendingPathComponent(".git").path),
              выход.resolvingSymlinksInPath().path == выход.path
        else { throw Отказ("Нужен постоянный каталог модуля в корне FUM") }
        let часть = План(выход: выход, таблица: таблица, группы: план.выбрать(ключи))
        let файлы = try часть.завершить(часть.группы)
        if !фм.fileExists(atPath: каталог.path) {
            try фм.createDirectory(at: каталог, withIntermediateDirectories: false)
        }
        try записатьВыпуск(выход, файлы)
        print("\(имя)\t\(цель)\t\(ключи.count)")
    }

    static func входНаследуемых(_ пути: [String]) throws -> String {
        guard (3...4).contains(пути.count) else { throw Отказ("Укажите графы и отчёт SIL. Для адресной диагностики можно добавить файл ключей") }
        let отчёт = URL(fileURLWithPath: пути[2])
        let реестр = try JSONDecoder().decode(РеестрSDK.self, from: Data(contentsOf: отчёт.appendingPathComponent("реестр.json")))
        guard реестр.цель == "arm64-apple-macos27.3",
              try Data(contentsOf: отчёт.appendingPathComponent("стадия.txt")) == Data((Компилятор.стадия + "\n").utf8)
        else { throw Отказ("Для входа macOS 27.3 нужен отчёт SIL этой цели") }
        // Тот же отбор сверяет карточки, графы и выражения с принятыми компилятором.
        // В этом режиме выдаём исходник в stdout, каталог выпуска не записываем.
        // По умолчанию подготовить сверяет все принятые выражения каждого модуля.
        // Файл выборки нужен только для адресного воспроизведения.
        let план = try подготовить(["--собрать-sdk", пути[1], пути[2], пути[2]] + пути.dropFirst(3))
        guard план.записи.allSatisfy({ запись in
            запись.имя.hasSuffix(".init") || (запись.указыватьВыход && запись.входы.count == 1 &&
                запись.выражение == "{ $0 as " + запись.выход + " }")
        }) else { throw Отказ("Ожидались инициализаторы или приведения к предку") }
        return try сгенерировать(план.группы.flatMap { $0 }, наследуемыеMacOS: true)
    }

    static func обновитьНаследуемые(_ пути: [String]) throws {
        guard пути.count == 4 else { throw Отказ("Укажите графы, отчёт SIL и каталог FUMA") }
        let каталог = URL(fileURLWithPath: пути[3], isDirectory: true).standardizedFileURL
        let файл = каталог.appendingPathComponent("macOS/Sources/ИсполнениеОператора/НаследуемыеИнициализаторы.swift")
        let фм = FileManager.default
        guard каталог.lastPathComponent == "FUMA",
              файл.resolvingSymlinksInPath().path == файл.path,
              фм.fileExists(atPath: каталог.appendingPathComponent("macOS/Package.swift").path)
        else { throw Отказ("Проверьте каталог назначения FUMA") }
        let новые = Data(try входНаследуемых(Array(пути.prefix(3))).utf8)
        if фм.fileExists(atPath: файл.path) {
            let старые = try Data(contentsOf: файл)
            guard старые.starts(with: Data((меткаПривязок + "\n").utf8)) else {
                throw Отказ("Отказ от замены файла без метки генератора")
            }
            if старые == новые { print("Без изменений"); return }
            try новые.write(to: файл, options: .atomic)
        } else {
            try новые.write(to: файл, options: .withoutOverwriting)
        }
        print("Обновлены наследуемые привязки")
    }

    static func дельтаВыпуска(_ пути: [String]) throws -> ДельтаРегистраций {
        let план = try подготовить(["--выпустить-sdk"] + пути.dropFirst())
        guard let сохранённые = try Библиотеки.исходники(план.выход) else {
            throw Отказ("Нужен сохранённый выпуск общих библиотек")
        }
        func записи(_ файлы: [String: Data]) throws -> [Регистрация] {
            try файлы.keys.sorted().filter { $0.hasPrefix("модуль-") && $0.hasSuffix(".swift") }.flatMap { имя in
                try регистрации(String(decoding: файлы[имя]!, as: UTF8.self), имя)
            }
        }
        let новые = try план.завершить(план.группы)
        return try дельтаРегистраций(записи(сохранённые), записи(новые))
    }

    static func собратьКаталог(_ пути: [String]) throws {
        let план = try подготовить(пути)
        let файлы = try план.завершить(план.группы)
        if пути.first == "--выпустить-sdk" {
            try записатьВыпуск(план.выход, файлы)
        } else {
            try FileManager.default.createDirectory(at: план.выход, withIntermediateDirectories: false)
            for (имя, данные) in файлы {
                try данные.write(to: план.выход.appendingPathComponent(имя), options: .withoutOverwriting)
            }
        }
    }

    private static func подготовить(_ пути: [String]) throws -> План {
        guard пути.count >= 4 else { throw Отказ("фум-привязки --собрать-sdk графы проверка новый-каталог [ключи.json [другие-каталоги-проверки…]]") }
        let выпуск = пути.first == "--выпустить-sdk"
        guard !выпуск || пути.count == 5 else {
            throw Отказ("фум-привязки --выпустить-sdk графы основной-отчёт каталог-выпуска отчёт-специализаций")
        }
        var остаток = !выпуск && пути.count >= 5 ? try прочитатьКлючи(пути[4]) : nil
        let графы = URL(fileURLWithPath: пути[1]).resolvingSymlinksInPath()
        let проверки = ([пути[2]] + пути.dropFirst(выпуск ? 4 : 5)).map { URL(fileURLWithPath: $0).resolvingSymlinksInPath() }
        guard Set(проверки).count == проверки.count else { throw Отказ("Повтор каталога проверки") }
        let выход = URL(fileURLWithPath: пути[3])
        func прочитать(_ база: URL, _ имя: String) throws -> Data {
            let файл = база.appendingPathComponent(имя).resolvingSymlinksInPath()
            guard файл.pathComponents.starts(with: база.pathComponents) else { throw Отказ("Путь вне каталога") }
            return try Data(contentsOf: файл)
        }
        let реестр = try прочитать(графы, "реестр.json")
        let цель = try JSONDecoder().decode(РеестрSDK.self, from: реестр).цель
        let версия = try ПлатформаApple(цель)
        for проверка in проверки {
            guard try реестр == прочитать(проверка, "реестр.json") else { throw Отказ("Изменился реестр SDK") }
        }
        let декодер = JSONDecoder()
        let файлы = FileManager.default
        if выпуск {
            let родитель = выход.deletingLastPathComponent()
            let корень = родитель.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            guard выход.path == выход.resolvingSymlinksInPath().path,
                  родитель.path == корень.appendingPathComponent("Приложения/FUMA/Привязки").path,
                  файлы.fileExists(atPath: корень.appendingPathComponent(".git").path),
                  выход.lastPathComponent == цель || выход.lastPathComponent.hasPrefix(цель + "-")
            else { throw Отказ("Требуется постоянный каталог выпуска в репозитории FUM") }
            var все = Set<String>()
            for проверка in проверки {
                guard try прочитать(проверка, "стадия.txt") == Data((Компилятор.стадия + "\n").utf8)
                else { throw Отказ("Выпуск требует отчётов Swift SIL") }
                let до = все.count
                for имя in try файлы.contentsOfDirectory(atPath: проверка.path)
                    where имя.hasPrefix("модуль-") && имя.hasSuffix(".json") {
                    let записи = try декодер.decode([String: Кандидат].self, from: прочитать(проверка, имя))
                    все.formUnion(записи.compactMap { $0.value.исход?.статус == "проверено" ? $0.key : nil })
                }
                guard все.count > до else { throw Отказ("Отчёт не добавил операций") }
            }
            остаток = все
        }
        var части: [[СписокПривязок]] = []
        let выбор = остаток
        var найденные = Set<String>()
        var количество: [String: Int] = [:]
        let исходы = ["проверено", "отклонено", "коллизия", "неизвестно"]
        var таблица = [(["модуль"] + исходы).joined(separator: "\t")]
        for проверка in проверки {
            var карты = try декодер.decode([String: String].self, from: прочитать(проверка, "карточки.json"))
            let отчёты = try файлы.contentsOfDirectory(atPath: проверка.path)
                .filter { $0.hasPrefix("модуль-") && $0.hasSuffix(".json") }
            guard !отчёты.isEmpty else { throw Отказ("Нет отчётов компилятора") }
            var модули = Set<String>()
            for индекс in отчёты.indices {
                let основа = "модуль-\(индекс)"
                let отчёт = try декодер.decode([String: Кандидат].self, from: прочитать(проверка, основа + ".json"))
                guard let ключ = отчёт.keys.first else { throw Отказ("Пустой отчёт") }
                let модуль = String(ключ.prefix { $0 != "." })
                guard модули.insert(модуль).inserted,
                      отчёт.keys.allSatisfy({ $0.hasPrefix(модуль + ".") }) else { throw Отказ("Смешаны модули") }
                let числа = исходы.map { статус in отчёт.values.filter { $0.исход?.статус == статус }.count }
                guard числа.reduce(0, +) == отчёт.count else { throw Отказ("Неполные исходы") }
                if проверки.count > 1, let выбор {
                    for ключ in отчёт.keys where выбор.contains(ключ) {
                        guard найденные.insert(ключ).inserted else { throw Отказ("Повтор ключа в отчётах: \(ключ)") }
                    }
                }
                let принятые = отчёт.filter {
                    $0.value.исход?.статус == "проверено" && (остаток?.contains($0.key) ?? true)
                }
                if остаток == nil {
                    таблица.append(([модуль] + числа.map(String.init)).joined(separator: "\t"))
                } else if !принятые.isEmpty {
                    количество[модуль, default: 0] += принятые.count
                }
                let источники = Set(принятые.values.map(\.граф))
                if принятые.isEmpty && остаток == nil { continue }
                var списки: [СписокПривязок] = []
                var разобранныеГрафы: [String: (Карточка, ПлатформаApple, Set<String>?) throws -> СписокПривязок] = [:]
                for имя in карты.keys.filter({ $0.hasPrefix(основа + "-") }).sorted() {
                    let граф = карты.removeValue(forKey: имя)!
                    if остаток != nil && !источники.contains(граф) { continue }
                    let карточка = try Карточка.прочитать(String(decoding: прочитать(проверка, имя), as: UTF8.self))
                    if let остаток {
                        if карточка.функции?.isEmpty != false, let ключи = карточка.сигнатуры,
                           остаток.isDisjoint(with: ключи) { continue }
                    }
                    var список = try областьВременныхОбъектов {
                        let разобранный = try разобранныеГрафы[граф] ?? СписокПривязок.разобратьГраф(прочитать(графы, граф))
                        разобранныеГрафы[граф] = разобранный
                        return try разобранный(карточка, версия, остаток)
                    }
                    if let остаток {
                        список = СписокПривязок(список, ключи: остаток)
                        if список.привязки.isEmpty { continue }
                    }
                    guard список.модуль == модуль,
                          список.привязки.allSatisfy({ запись in
                              guard let исход = принятые[запись.ключ] else { return false }
                              return исход.граф == граф && (исход.зависимости ?? []) == запись.зависимости
                                  && исход.специализация == запись.специализация
                          }) else {
                        throw Отказ("Изменился источник карточки \(имя)")
                    }
                    списки.append(список)
                }
                // Импорт действует на весь Swift-файл. Сохраняем границы проверки,
                // чтобы, например, SwiftUI.Transaction не перекрыл StoreKit.Transaction.
                let группы = Dictionary(grouping: списки) { $0.привязки.first?.зависимости ?? [] }
                let ожидания = Dictionary(grouping: принятые.keys) { принятые[$0]!.зависимости ?? [] }
                guard Set(группы.keys) == Set(ожидания.keys) else { throw Отказ("Неполные группы импортов") }
                for зависимости in группы.keys.sorted(by: { $0.lexicographicallyPrecedes($1) }) {
                    let номер = части.count
                    let вызовы = Dictionary(uniqueKeysWithValues: ожидания[зависимости]!.map { ($0, принятые[$0]!.вызов) })
                    let группа = группы[зависимости]!
                    try проверитьЧасть(группа, ожидания: вызовы, номер: номер)
                    части.append(группа)
                }
                остаток?.subtract(принятые.keys)
            }
            guard карты.isEmpty else { throw Отказ("Есть карточка без отчёта") }
        }
        for модуль in количество.keys.sorted() {
            таблица.append("\(модуль)\t\(количество[модуль]!)\t0\t0\t0")
        }
        if let остаток, !остаток.isEmpty {
            throw Отказ("Нет проверенных сигнатур для \(остаток.sorted().joined(separator: ", "))")
        }
        guard !части.isEmpty else { throw Отказ("Нет полного комплекта карточек") }
        return План(выход: выход, таблица: Data((таблица.joined(separator: "\n") + "\n").utf8), группы: части)
    }

    static func сМанифестом(_ данные: [String: Data]) -> [String: Data] {
        var содержимое = данные
        let имена = содержимое.keys.sorted { $0.utf8.lexicographicallyPrecedes($1.utf8) }
        let суммы = имена.map { имя in
            let хеш = ХешSDK.байты(содержимое[имя]!).map { String(format: "%02x", $0) }.joined()
            return хеш + "  " + имя + "\n"
        }.joined()
        содержимое["SHA256SUMS"] = Data(суммы.utf8)
        return содержимое
    }

    static func замена(_ имя: String, _ прежний: String, _ новые: [String: Data],
                       _ состав: Set<String>, читать: (String) throws -> Data) throws -> [String: Data] {
        guard let после = новые[имя], состав == Set(новые.keys).union(["SHA256SUMS"]) else {
            throw Отказ("Изменился состав выпуска")
        }
        let до = try читать(имя)
        guard ХешSDK.байты(до).map({ String(format: "%02x", $0) }).joined() == прежний,
              до != после else { throw Отказ("Неверная исходная часть " + имя) }
        var исходные = новые
        исходные[имя] = до
        for (файл, байты) in сМанифестом(исходные) {
            guard try читать(файл) == байты else { throw Отказ("Изменился " + файл) }
        }
        return [имя: после, "SHA256SUMS": сМанифестом(новые)["SHA256SUMS"]!]
    }

    private static func записатьВыпуск(_ выход: URL, _ данные: [String: Data]) throws {
        let файлы = FileManager.default
        guard выход.path == выход.resolvingSymlinksInPath().path else { throw Отказ("Подменён каталог выпуска") }
        let имена = данные.keys.sorted { $0.utf8.lexicographicallyPrecedes($1.utf8) }
        let содержимое = сМанифестом(данные)
        if файлы.fileExists(atPath: выход.path) {
            if let общие = try Библиотеки.исходники(выход) {
                guard общие == данные else { throw Отказ("Изменился выпуск из библиотеки") }
                return
            }
        } else {
            // Файл сумм появляется последним. Неполный выпуск не перезаписываем.
            try файлы.createDirectory(at: выход, withIntermediateDirectories: false)
            for имя in имена + ["SHA256SUMS"] {
                try содержимое[имя]!.write(to: выход.appendingPathComponent(имя), options: .withoutOverwriting)
            }
        }
        let есть = Set(try файлы.contentsOfDirectory(atPath: выход.path)).subtracting(["README.md"])
        guard есть == Set(содержимое.keys) else { throw Отказ("Изменился состав выпуска") }
        for (имя, данные) in содержимое {
            let файл = выход.appendingPathComponent(имя)
            guard файл.path == файл.resolvingSymlinksInPath().path,
                  try Data(contentsOf: файл) == данные else { throw Отказ("Изменился \(имя)") }
        }
    }

    struct Сверка: Encodable {
        var сохранились = 0
        var уточнения: [String: String] = [:]
        var потери: [String] = []
        var новые = 0
    }

    static func сравнить(_ было: [String: String], _ стало: [String: String]) -> Сверка {
        struct Операция: Hashable {
            let имя: String
            let вызов: String
            init(_ ключ: String, _ выражение: String) {
                имя = String(ключ.prefix { $0 != "(" })
                вызов = выражение
            }
        }
        let прежние = Dictionary(grouping: было.keys.filter { стало[$0] == nil }) { Операция($0, было[$0]!) }
        let новые = Dictionary(grouping: стало.keys.filter { было[$0] == nil }) { Операция($0, стало[$0]!) }
        var итог = Сверка()
        for (ключ, выражение) in было {
            if стало[ключ] == выражение { итог.сохранились += 1 }
            else if стало[ключ] == nil {
                let операция = Операция(ключ, выражение)
                if прежние[операция]?.count == 1, let замены = новые[операция], замены.count == 1 {
                    итог.уточнения[ключ] = замены[0]
                } else { итог.потери.append(ключ) }
            } else { итог.потери.append(ключ) }
        }
        итог.потери.sort()
        итог.новые = стало.count - итог.сохранились - итог.уточнения.count
        return итог
    }

    static func сверить(_ пути: [String]) throws {
        guard пути.count == 3 else { throw Отказ("фум-привязки --сравнить-sdk прежняя-проверка новая-проверка") }
        let было = URL(fileURLWithPath: пути[1])
        let стало = URL(fileURLWithPath: пути[2])
        guard try Data(contentsOf: было.appendingPathComponent("реестр.json")) ==
                  Data(contentsOf: стало.appendingPathComponent("реестр.json")) else {
            throw Отказ("Разные реестры SDK")
        }
        func принятые(_ папка: URL) throws -> [String: String] {
            let декодер = JSONDecoder()
            let карты = try декодер.decode([String: String].self, from: Data(contentsOf: папка.appendingPathComponent("карточки.json")))
            var ключи: Set<String> = []
            for имя in карты.keys {
                guard имя.range(of: #"\Aмодуль-[0-9]+-[0-9]+\.md\z"#, options: .regularExpression) != nil else {
                    throw Отказ("Некорректное имя карточки")
                }
                let текст = try String(contentsOf: папка.appendingPathComponent(имя), encoding: .utf8)
                let выбор = try Карточка.прочитать(текст)
                guard let список = выбор.сигнатуры, ключи.isDisjoint(with: список) else { throw Отказ("Повтор ключа") }
                ключи.formUnion(список)
            }
            let отчёты = try FileManager.default.contentsOfDirectory(atPath: папка.path)
                .filter { $0.hasPrefix("модуль-") && $0.hasSuffix(".json") }
            var результат: [String: String] = [:]
            for индекс in отчёты.indices {
                let данные = try Data(contentsOf: папка.appendingPathComponent("модуль-\(индекс).json"))
                let отчёт = try декодер.decode([String: Кандидат].self, from: данные)
                for (ключ, запись) in отчёт where запись.исход?.статус == "проверено" {
                    guard ключи.remove(ключ) != nil else { throw Отказ("Неожиданный ключ \(ключ)") }
                    результат[ключ] = запись.вызов
                }
            }
            guard ключи.isEmpty, !результат.isEmpty else { throw Отказ("Неполный комплект отчётов") }
            return результат
        }
        let итог = try сравнить(принятые(было), принятые(стало))
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys]
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(итог) + Data([10]))
        guard итог.потери.isEmpty else { throw Отказ("Утрачены или изменены выражения SDK") }
    }

    static let меткаЛитерала = "Одиночная проба, чистый контроль и совпавший повтор. "

    // Относим отказ к выражению только при одной известной диагностике.
    // Не меняем флаги компилятора и не допускаем ключ по результату контроля.
    static func отказЛитерала(_ число: Int, _ код: Int32, _ текст: String,
                              контроль: () throws -> (Int32, String),
                              повтор: () throws -> (Int32, String)) rethrows -> String? {
        guard число == 1, код == 1,
              текст.wholeMatch(of: #/<unknown>:0: error: '[+-]?[0-9]+(?:\.[0-9]+)?(?:[Ee][+-]?[0-9]+)?' underflows and loses precision during conversion to '(?:Float16|Float|Double)'\n/#) != nil
        else { return nil }
        let (пустой, журнал) = try контроль()
        guard пустой == 0, журнал.isEmpty else { return nil }
        let (снова, сообщение) = try повтор()
        guard снова == 1, сообщение.utf8.elementsEqual(текст.utf8) else { return nil }
        return меткаЛитерала + текст.dropLast()
    }

    private struct Компилятор {
        static let стадия = "-emit-sil"
        let sdk: URL?
        let цель: String
        let выход: URL
        var swiftc: URL? = nil

        private func собрать(_ файл: URL, _ строки: [String]) throws -> (Int32, String) {
            try Data(строки.joined(separator: "\n").utf8).write(to: файл, options: .withoutOverwriting)
            let диагностика = файл.appendingPathExtension("log")
            try Data().write(to: диагностика, options: .withoutOverwriting)
            let журнал = try FileHandle(forWritingTo: диагностика)
            defer { try? журнал.close() }

            let процесс = Process()
            процесс.executableURL = swiftc ?? URL(fileURLWithPath: "/usr/bin/xcrun")
            // Диагностика передачи sending и владения появляется после проверки типов.
            процесс.arguments = (swiftc == nil ? ["swiftc"] : []) + [Self.стадия, "-o", "/dev/null", "-swift-version", "6", "-strict-concurrency=complete",
                                 "-warnings-as-errors", "-diagnostic-style", "llvm", "-no-color-diagnostics",
                                 "-target", цель, "-module-name", "ПроверкаFUMA",
                                 "-module-cache-path", выход.appendingPathComponent(".cache").path] +
                (sdk.map { ["-sdk", $0.path] } ?? []) + [файл.path]
            настроитьКомпилятор(процесс, выход)
            процесс.standardInput = FileHandle.nullDevice
            процесс.standardOutput = журнал
            процесс.standardError = журнал
            try процесс.run()
            процесс.waitUntilExit()
            let код = процесс.terminationReason == .exit ? процесс.terminationStatus : -процесс.terminationStatus
            return (код, try String(contentsOf: диагностика, encoding: .utf8))
        }

        func проверить(_ модуль: String, _ вызовы: [Кандидат], _ номер: Int, зависимости: [String] = [], изоляция: Bool = false) throws -> (Int32, [Int: String]) {
            let файл = выход.appendingPathComponent("пакет-\(номер).swift")
            let параметры = изоляция ? "each T, U" : "each T: Sendable, U: Sendable"
            var строки = [меткаПривязок, "import Foundation", "import " + импортSDK(модуль),
                          "func принять<\(параметры)>(_ f: \(изоляция ? "@MainActor " : "")@Sendable (repeat each T) throws -> U) {}"]
            let первый = изоляция ? "V" : "V: Sendable"
            строки.append("func принятьИзменение<\(первый), \(параметры)>(_ f: \(изоляция ? "@MainActor " : "")@Sendable (inout V, repeat each T) throws -> U) {}")
            строки.append("func принятьОжидание<\(параметры)>(_ f: \(изоляция ? "@MainActor " : "")@Sendable (repeat each T) async throws -> U) {}")
            if модуль == "Foundation", цель.contains("-apple-macos") { строки.append("import AppKit") }
            строки += зависимости.map { "import " + $0 }
            if вызовы.contains(where: { $0.вызов.contains("ВладелецAPI<") }) {
                строки += исходникВладельца.components(separatedBy: "\n")
            }
            let первая = строки.count + 1
            строки += вызовы.enumerated().map { индекс, кандидат in
                let функция = кандидат.запись!.ожидает ? "принятьОжидание" : кандидат.запись!.изменяет ? "принятьИзменение" : "принять"
                return "func проба\(индекс)() { \(функция)(\(кандидат.вызов)) }"
            }
            let (код, текст) = try собрать(файл, строки)
            if let причина = try отказЛитерала(вызовы.count, код, текст, контроль: {
                // Сохраняем импорты, вспомогательные типы, изоляцию и саму функцию.
                let контроль = выход.appendingPathComponent("пакет-\(номер)-контроль.swift")
                return try собрать(контроль, строки.dropLast() + ["func проба0() {}"])
            }, повтор: {
                try собрать(выход.appendingPathComponent("пакет-\(номер)-повтор.swift"), строки)
            }) {
                return (1, [0: причина])
            }
            var ошибки: [Int: String] = [:]
            let префикс = файл.path + ":"
            for строка in текст.split(separator: "\n") where строка.hasPrefix(префикс) {
                let поля = строка.dropFirst(префикс.count).split(separator: ":", maxSplits: 3)
                guard поля.count == 4, let ряд = Int(поля[0]), [" error", " warning"].contains(поля[2]) else { continue }
                let индекс = ряд < первая ? -1 : ряд - первая
                if ошибки[индекс] == nil ||
                    (индекс == -1 && ошибки[индекс]?.hasSuffix("[#AddPreconcurrencyImport]") == true) {
                    ошибки[индекс] = поля[3].trimmingCharacters(in: .whitespaces)
                }
            }
            if код == 1, ошибки.isEmpty,
               let причина = текст.split(separator: "\n").first(where: { $0.hasPrefix("<unknown>:0: error: ") }) {
                ошибки[-1] = String(причина)
            }
            return (код, ошибки)
        }
    }

    private struct СтрокаLinux: Codable {
        let граф: String
        let sha256: String
        let ключ: String
        let выражение: String
        let исход: Исход
    }

    static func исходникиLinux(_ пути: [String]) throws {
        guard пути.count >= 4 else {
            throw Отказ("Укажите отчёт SIL, новый каталог и графы Linux")
        }
        let отбор = пути[0] == "--исходник-отбора-linux"
        guard !отбор || пути.count >= 5 else { throw Отказ("Укажите файл ключей и графы Linux") }
        let ключи = try отбор ? прочитатьКлючи(пути[3]) : nil
        let строки = try JSONDecoder().decode([СтрокаLinux].self,
            from: Data(contentsOf: URL(fileURLWithPath: пути[1])))
        let поГрафу = Dictionary(grouping: строки, by: \.sha256)
        var прочитаны = Set<String>()
        var поКлючу: [String: (модуль: String, запись: Привязка)] = [:]
        for путь in пути.dropFirst(отбор ? 4 : 3) {
            let адрес = URL(fileURLWithPath: путь)
            let данные = try Data(contentsOf: адрес)
            let sha256 = ТочкаSIL.хэш(данные)
            let (модуль, записи) = try кандидатыПрофиляLinux(данные)
            guard прочитаны.insert(sha256).inserted else { throw Отказ("Повтор графа " + адрес.lastPathComponent) }
            let сверка = поГрафу[sha256] ?? []
            guard сверка.count == записи.count else { throw Отказ("Неполный SIL-отчёт " + адрес.lastPathComponent) }
            for (запись, строка) in zip(записи, сверка) {
                guard строка.граф == адрес.lastPathComponent, строка.ключ == запись.ключ,
                      строка.выражение == запись.вызов, ["проверено", "отклонено"].contains(строка.исход.статус) else {
                    throw Отказ("Не совпала сверка SIL для " + запись.ключ)
                }
                guard строка.исход.статус == "проверено" else { continue }
                if let прежняя = поКлючу[запись.ключ] {
                    guard прежняя.модуль == модуль,
                          регистрацияSDK(прежняя.запись, ключ: запись.ключ) == регистрацияSDK(запись, ключ: запись.ключ) else {
                        throw Отказ("Несовместимые регистрации " + запись.ключ)
                    }
                } else {
                    поКлючу[запись.ключ] = (модуль, запись)
                }
            }
        }
        guard Set(поГрафу.keys).isSubset(of: прочитаны), !поКлючу.isEmpty else { throw Отказ("Лишний или пустой отчёт SIL") }
        if let ключи {
            guard ключи.isSubset(of: Set(поКлючу.keys)) else { throw Отказ("Среди ключей отбора есть непроверенные") }
            поКлючу = поКлючу.filter { ключи.contains($0.key) }
        }
        struct Импорты: Hashable {
            let модуль: String
            let зависимости: [String]
        }
        let группы = Dictionary(grouping: поКлючу.values) {
            Импорты(модуль: $0.модуль, зависимости: $0.запись.импортыКода)
        }
        let порядок = группы.keys.sorted {
            $0.модуль == $1.модуль
                ? $0.зависимости.lexicographicallyPrecedes($1.зависимости)
                : $0.модуль < $1.модуль
        }
        let выход = URL(fileURLWithPath: пути[2]).standardizedFileURL
        try FileManager.default.createDirectory(at: выход, withIntermediateDirectories: false)
        if пути[0] == "--пробы-ссылок-linux" {
            var ключи: [String] = []
            for (номер, импорты) in порядок.enumerated() {
                let записи = группы[импорты]!.map(\.запись).sorted { $0.ключ < $1.ключ }
                var строки = [меткаПривязок]
                строки += Set(["Foundation", импортSDK(импорты.модуль)] + импорты.зависимости).sorted().map { "import " + $0 }
                if записи.contains(where: { $0.вызов.contains("ВладелецAPI<") }) { строки.append(исходникВладельца) }
                строки.append("@MainActor @inline(never) private func observe<T>(_ value: T) {}")
                for запись in записи {
                    строки.append("@MainActor public func probe\(ключи.count)() { observe(\(запись.вызов)) }")
                    ключи.append(запись.ключ)
                }
                let код = строки.joined(separator: "\n") + "\n"
                try Data(код.utf8).write(to: выход.appendingPathComponent("Пробы\(номер).swift"),
                                       options: .withoutOverwriting)
            }
            try документJSON(ключи).write(to: выход.appendingPathComponent("ключи.json"), options: .withoutOverwriting)
            return
        }
        for (номер, импорты) in порядок.enumerated() {
            let набор = СписокПривязок(модуль: импорты.модуль,
                                     проверенныеLinux: группы[импорты]!.map(\.запись))
            let код = try сгенерировать([набор], точкаПодключения: "кандидатыLinux\(номер)")
            try Data(код.utf8).write(to: выход.appendingPathComponent("Модуль\(номер).swift"),
                                    options: .withoutOverwriting)
        }
        let подключение = try сгенерировать([], части: Array(порядок.indices),
                                             точкаПодключения: "подключитьКандидатовLinux", префиксЧастей: "кандидатыLinux")
        try Data(подключение.utf8).write(to: выход.appendingPathComponent("Подключение.swift"),
                                        options: .withoutOverwriting)
    }

    static func проверитьLinux(_ пути: [String]) throws {
        guard пути.count >= 4, пути[1].hasPrefix("/"), FileManager.default.isExecutableFile(atPath: пути[1]) else {
            throw Отказ("--проверить-sil-linux /путь/к/swiftc новый-каталог граф.symbols.json …")
        }
        let выход = URL(fileURLWithPath: пути[2]).standardizedFileURL
        try FileManager.default.createDirectory(at: выход, withIntermediateDirectories: false)
        let swiftc = URL(fileURLWithPath: пути[1])
        let версия = try ТочкаSIL.версияSwift(выход, swiftc: swiftc)
        guard let первая = String(decoding: версия, as: UTF8.self).split(separator: "\n").first,
              первая == ЦельГрафаLinux.компилятор else {
            throw Отказ("Для проверки SIL Linux нужен Swift 6.2.4")
        }
        let компилятор = Компилятор(sdk: nil, цель: "aarch64-unknown-linux-gnu", выход: выход, swiftc: swiftc)
        var номер = 0
        var отчёт: [СтрокаLinux] = []
        for путь in пути.dropFirst(3) {
            let данные = try Data(contentsOf: URL(fileURLWithPath: путь))
            let (модуль, записи) = try кандидатыПрофиляLinux(данные)
            let граф = URL(fileURLWithPath: путь).lastPathComponent
            let sha256 = ТочкаSIL.хэш(данные)
            let поИмпортам = Dictionary(grouping: записи.indices) { записи[$0].импортыКода }
            var исходы: [String: Исход] = [:]
            for зависимости in поИмпортам.keys.sorted(by: { $0.lexicographicallyPrecedes($1) }) {
                let индексы = поИмпортам[зависимости]!
                for начало in stride(from: 0, to: индексы.count, by: 256) {
                    let часть = индексы[начало..<min(начало + 256, индексы.count)].map(String.init)
                    let итоги = try пакет(часть) { проверяемые in
                        номер += 1
                        return try компилятор.проверить(модуль, проверяемые.map { ключ in
                            let запись = записи[Int(ключ)!]
                            return Кандидат(вызов: запись.вызов, граф: граф, запись: запись)
                        }, номер, зависимости: зависимости)
                    }
                    исходы.merge(итоги) { прежний, _ in прежний }
                }
            }
            for (индекс, запись) in записи.enumerated() {
                guard let исход = исходы[String(индекс)] else { throw Отказ("Неполная проверка " + граф) }
                отчёт.append(СтрокаLinux(граф: граф, sha256: sha256, ключ: запись.ключ,
                                    выражение: запись.вызов, исход: исход))
            }
        }
        try FileHandle.standardOutput.write(contentsOf: документJSON(отчёт))
    }

    static func диагностика(_ пути: [String]) throws {
        guard пути.count == 2 || пути.count == 4 else {
            throw Отказ("фум-привязки --диагностика-sdk каталог-SIL [статус признак]")
        }
        let сводка = try ДиагностикаSDK.прочитать(URL(fileURLWithPath: пути[1]), стадия: Компилятор.стадия)
        let данные = try пути.count == 2 ? документJSON(сводка.итог) : документJSON(сводка.ключи(пути[2], пути[3]))
        try FileHandle.standardOutput.write(contentsOf: данные)
    }

    static func выполнить(_ аргументы: [String]) throws {
        var пути = аргументы
        var предыдущий: URL?
        if let позиция = пути.firstIndex(of: "--продолжить-из") {
            guard позиция >= 4, позиция == пути.count - 2 else {
                throw Отказ("Укажите --продолжить-из каталог в конце команды")
            }
            предыдущий = URL(fileURLWithPath: пути.removeLast()).resolvingSymlinksInPath()
            пути.removeLast()
        }
        guard пути.count >= 4 else { throw Отказ("фум-привязки --проверить-sdk SDK реестр новый-каталог [модули]") }
        let sdk = URL(fileURLWithPath: пути[1]).resolvingSymlinksInPath()
        let корень = URL(fileURLWithPath: пути[2]).resolvingSymlinksInPath()
        let выход = URL(fileURLWithPath: пути[3]).resolvingSymlinksInPath()
        var план: [String: [Специализация]]?
        if пути[0] == "--проверить-специализации" {
            guard пути.count == 5 else { throw Отказ("После каталога проверки нужен путь к плану JSON") }
            план = try JSONDecoder().decode([String: [Специализация]].self, from: Data(contentsOf: URL(fileURLWithPath: пути[4])))
            guard план?.isEmpty == false else { throw Отказ("Пустой план специализаций") }
        }
        var ключи: Set<String>?
        if пути[0] == "--проверить-ключи" {
            guard пути.count >= 5 else { throw Отказ("После каталога проверки нужен файл ключей") }
            ключи = try прочитатьКлючи(пути[4])
        }
        let данные = try Data(contentsOf: корень.appendingPathComponent("реестр.json"))
        let выбор: Set<String>
        if пути[0] == "--перепроверить-группу-sdk" {
            guard пути.count == 7, предыдущий == nil else {
                throw Отказ("фум-привязки --перепроверить-группу-sdk SDK реестр новый-каталог прежний-SIL статус признак")
            }
            let сводка = try ДиагностикаSDK.прочитать(URL(fileURLWithPath: пути[4]), стадия: Компилятор.стадия,
                                                    реестрДляПовтора: данные)
            let список = try сводка.ключи(пути[5], пути[6])
            ключи = Set(список)
            выбор = Set(список.map { String($0.prefix { $0 != "." }) })
        } else {
            выбор = план == nil ? Set(пути.dropFirst(ключи == nil ? 4 : 5)) : []
        }
        let реестр = try JSONDecoder().decode(РеестрSDK.self, from: данные)
        let система = try ПлатформаApple(реестр.цель)
        let настройки = try Data(contentsOf: sdk.appendingPathComponent("SDKSettings.json"))
        try система.проверитьSDK(настройки)
        try ПубличныеИмпортыSDK.сверить(sdk)
        let версия = ХешSDK.байты(настройки).map { String(format: "%02x", $0) }.joined()
        if let выпуск = реестр.выпускSDK, try РеестрSDK.выпуск(настройки) != выпуск {
            throw Отказ("Не совпал выпуск SDK")
        }
        guard версия == реестр.версия, выбор.isSubset(of: Set(реестр.модули.map(\.имя))) else {
            throw Отказ("Проверьте версию SDK и имена модулей")
        }
        if let предыдущий {
            guard try данные == Data(contentsOf: предыдущий.appendingPathComponent("реестр.json")) else {
                throw Отказ("Изменился реестр предыдущей проверки")
            }
        }
        var отсев = [ОтсевСпециализации]()
        let наследование = пути[0] == "--проверить-наследуемые-sdk"
        guard !наследование || !выбор.isEmpty else { throw Отказ("Укажите модули для проверки наследуемых инициализаторов") }
        var набор = try собрать(корень, реестр, выбор, версия: система, план: план, ключи: ключи,
                               толькоНаследуемые: наследование) { отсев.append($0) }
        if наследование && набор.isEmpty { throw Отказ("Нет наследуемых кандидатов для проверки SIL") }
        if план != nil && набор.isEmpty { throw Отказ("Нет совместимых кандидатов для проверки SIL") }
        try FileManager.default.createDirectory(at: выход, withIntermediateDirectories: false)
        try данные.write(to: выход.appendingPathComponent("реестр.json"))
        if план != nil {
            try документJSON(отсев).write(to: выход.appendingPathComponent("отсев-специализаций.json"), options: .withoutOverwriting)
        }
        var диагностика = ДиагностикаSDK(цель: реестр.цель, реестр: данные)
        let группы = Dictionary(grouping: набор.keys.sorted()) { String($0.prefix { $0 != "." }) }
        let компилятор = Компилятор(sdk: sdk, цель: реестр.цель, выход: выход)
        guard let программа = Bundle.main.executableURL else { throw Отказ("Не найден генератор") }
        let контекст = try ТочкаSIL.хэш(документJSON([
            Компилятор.стадия, sdk.path, ТочкаSIL.хэш(данные),
            ТочкаSIL.хэш(Data(contentsOf: программа)), ТочкаSIL.хэш(ТочкаSIL.версияSwift(выход))
        ]))
        var номер = 0
        var карточки: [String: String] = [:]
        for (индекс, модуль) in группы.keys.sorted().enumerated() {
            let все = группы[модуль, default: []]
            let имяОтчёта = "модуль-\(индекс).json"
            let вход = Dictionary(uniqueKeysWithValues: все.map { ($0, набор[$0]!) })
            let точка = try ТочкаSIL(контекст: контекст, вход: документJSON(вход))
            if let предыдущий, let сохранено = try точка.прочитать(предыдущий.appendingPathComponent(имяОтчёта)) {
                let готовые = try JSONDecoder().decode([String: Кандидат].self, from: сохранено)
                guard Set(готовые.keys) == Set(все), готовые.values.allSatisfy({ $0.исход != nil }) else {
                    throw Отказ("Неполная контрольная точка " + модуль)
                }
                for (ключ, запись) in готовые { набор[ключ] = запись }
                try FileHandle.standardError.write(contentsOf: Data("Восстановлен \(модуль)\n".utf8))
            }
            let группыИмпортов = Dictionary(grouping: все.filter { набор[$0]?.исход == nil }) {
                набор[$0]!.зависимости ?? []
            }
            for зависимости in группыИмпортов.keys.sorted(by: { $0.lexicographicallyPrecedes($1) }) {
                let ключи = группыИмпортов[зависимости]!
                let размер = 256
                for начало in stride(from: 0, to: ключи.count, by: размер) {
                    let часть = Array(ключи[начало..<min(начало + размер, ключи.count)])
                    let итоги = try пакет(часть) { проверяемые in
                        номер += 1
                        return try компилятор.проверить(модуль, проверяемые.map { набор[$0]! }, номер, зависимости: зависимости)
                    }
                    for (ключ, исход) in итоги { набор[ключ]?.исход = исход }
                }
                // Повторяем только адресно отклонённые выражения. Текст диагностики
                // зависит от версии компилятора и языка, поэтому не служит фильтром.
                let повтор = ключи.filter { набор[$0]?.исход?.статус == "отклонено" }
                for ключ in повтор {
                    var кандидат = набор[ключ]!
                    var запись = кандидат.запись!
                    запись.главныйАктор = true
                    кандидат.безИзоляции = кандидат.исход
                    кандидат.вызов = запись.вызов
                    набор[ключ] = кандидат
                }
                for начало in stride(from: 0, to: повтор.count, by: размер) {
                    let часть = Array(повтор[начало..<min(начало + размер, повтор.count)])
                    let итоги = try пакет(часть) { проверяемые in
                        номер += 1
                        return try компилятор.проверить(модуль, проверяемые.map { набор[$0]! },
                                                         номер, зависимости: зависимости, изоляция: true)
                    }
                    for (ключ, исход) in итоги { набор[ключ]?.исход = исход }
                }
            }
            let отчёт = Dictionary(uniqueKeysWithValues: все.map { ($0, набор[$0]!) })
            let результат = try документJSON(отчёт)
            let файл = выход.appendingPathComponent(имяОтчёта)
            try результат.write(to: файл, options: .atomic)
            try точка.закрепить(файл, результат)
            try диагностика.добавить(отчёт.mapValues {
                guard let исход = $0.исход else { throw Отказ("Неполная проверка") }
                return исход
            }, данные: результат)
            let прошли = все.filter { набор[$0]?.исход?.статус == "проверено" }
            struct Источник: Hashable { let граф: String; let зависимости: [String]; let специализация: Специализация? }
            let графы = Dictionary(grouping: прошли) {
                Источник(граф: набор[$0]!.граф, зависимости: набор[$0]!.зависимости ?? [], специализация: набор[$0]!.специализация)
            }
            let порядок = графы.keys.sorted {
                if $0.граф != $1.граф { return $0.граф < $1.граф }
                return графы[$0]![0] < графы[$1]![0]
            }
            for источник in порядок {
                struct Выбор: Encodable {
                    let модуль: String
                    let сигнатуры: [String]
                    let специализация: Специализация?
                    let главныйАктор: [String]
                }
                let граф = источник.граф
                let сигнатуры = графы[источник]!
                let выбор = Выбор(модуль: модуль, сигнатуры: сигнатуры, специализация: источник.специализация,
                                  главныйАктор: сигнатуры.filter { набор[$0]?.безИзоляции != nil })
                let json = String(decoding: try документJSON(выбор).dropLast(), as: UTF8.self)
                let имя = "модуль-\(индекс)-\(карточки.count).md"
                let карточка = "# \(модуль)\n\n```json\n\(json)\n```\n"
                try Data(карточка.utf8).write(to: выход.appendingPathComponent(имя))
                карточки[имя] = граф
            }
            try FileHandle.standardOutput.write(contentsOf: Data("\(модуль)\t\(все.count)\t\(прошли.count)\n".utf8))
        }
        guard набор.values.allSatisfy({ $0.исход != nil }) else { throw Отказ("Неполная проверка") }
        try документJSON(карточки).write(to: выход.appendingPathComponent("карточки.json"), options: .atomic)
        try документJSON(диагностика.итог).write(to: выход.appendingPathComponent(ДиагностикаSDK.файл),
                                                options: .withoutOverwriting)
        try Data((Компилятор.стадия + "\n").utf8)
            .write(to: выход.appendingPathComponent("стадия.txt"), options: .withoutOverwriting)
    }
}
