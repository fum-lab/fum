#if os(Linux)
import Glibc
#else
import Darwin
#endif
import Foundation

/// Только для документов. Поток JSONL и байты для сверки имеют собственный формат.
func документJSON<T: Encodable>(_ значение: T) throws -> Data {
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
    return try кодировщик.encode(значение) + Data([10])
}

/// xcrun может завершиться по сигналу при не-ASCII байте в TMPDIR.
func настроитьКомпилятор(_ процесс: Process, _ выход: URL) {
    let относительный = выход.path.utf8.contains { $0 >= 128 }
    if относительный { процесс.currentDirectoryURL = выход }
    процесс.environment = ["PATH": "/usr/bin:/bin", "HOME": выход.path,
                           "TMPDIR": относительный ? "." : выход.path]
}

struct ПлатформаApple: Sendable {
    let номер: (Int, Int, Int)
    static let исходная = Self(номер: (14, 0, 0))
    var текст: String {
        "\(номер.0).\(номер.1)" + (номер.2 == 0 ? "" : ".\(номер.2)")
    }

    let домен: String
    let sdk: String

    private init(номер: (Int, Int, Int)) {
        self.номер = номер
        домен = "macOS"
        sdk = "macosx"
    }

    func проверитьSDK(_ настройки: Data) throws {
        let объект = try JSONSerialization.jsonObject(with: настройки) as? [String: Any]
        guard let цели = объект?["SupportedTargets"] as? [String: Any], цели[sdk] != nil
        else { throw Отказ("SDK не поддерживает цель " + sdk) }
    }

    init(_ цель: String) throws {
        let поля = цель.components(separatedBy: "-")
        guard поля.count == 3 || (поля.count == 4 && поля[3] == "simulator"),
              поля[1] == "apple", ["arm64", "arm64e", "x86_64", "x86_64h"].contains(поля[0])
        else { throw Отказ("Недопустимая цель Apple") }
        let симулятор = поля.count == 4
        let имя = String(поля[2].prefix { $0.isLetter })
        switch имя {
        case "macos", "macosx":
            guard !симулятор else { throw Отказ("Нет симулятора macOS") }
            домен = "macOS"; sdk = "macosx"
        case "ios": домен = "iOS"; sdk = симулятор ? "iphonesimulator" : "iphoneos"
        case "xros": домен = "visionOS"; sdk = симулятор ? "xrsimulator" : "xros"
        case "tvos": домен = "tvOS"; sdk = симулятор ? "appletvsimulator" : "appletvos"
        case "watchos": домен = "watchOS"; sdk = симулятор ? "watchsimulator" : "watchos"
        default: throw Отказ("Неизвестная платформа Apple")
        }
        let части = поля[2].dropFirst(имя.count).split(separator: ".", omittingEmptySubsequences: false)
        let числа = части.compactMap { часть -> Int? in
            guard часть.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
            return Int(часть)
        }
        guard (1...3).contains(числа.count), числа.count == части.count, числа[0] > 0
        else { throw Отказ("Недопустимая версия платформы Apple") }
        номер = (числа[0], числа.count >= 2 ? числа[1] : 0, числа.count == 3 ? числа[2] : 0)
    }
}

struct РеестрSDK: Codable {
    struct Модуль: Codable {
        let имя: String
        let источники: [String]
        var каталог: String?
        var статус = "ожидает"
        var код: Int32?
        var графы: [String: Int] = [:]
        var причина: String?
    }

    let цель: String
    let версия: String
    let выпускSDK: String?

    static func выпуск(_ данные: Data) throws -> String {
        struct Настройки: Decodable { let Version: String }
        return try JSONDecoder().decode(Настройки.self, from: данные).Version
    }
    var модули: [Модуль]

    static func найти(_ sdk: URL) throws -> [Модуль] {
        let файлы = FileManager.default
        var список: [String: Set<String>] = [:]
        func добавить(_ имя: String, _ путь: String) {
            guard имя.range(of: #"\A[A-Za-z_][A-Za-z_0-9]*\z"#, options: .regularExpression) != nil else { return }
            список[имя, default: []].insert(путь)
        }

        // Строки и комментарии пропускаются целиком, включая фигурные скобки внутри них.
        let лексемы = try NSRegularExpression(pattern:
            #"//[^\n]*|/\*[\s\S]*?\*/|"(?:\\.|[^"\\])*"|[{}]|\bmodule\s+([A-Za-z_][A-Za-z_0-9]*)"#)
        func прочитатьКарту(_ путь: String) throws {
            let текст = try String(contentsOf: sdk.appendingPathComponent(путь), encoding: .utf8)
            let строка = текст as NSString
            var глубина = 0
            for часть in лексемы.matches(in: текст, range: NSRange(location: 0, length: строка.length)) {
                switch строка.substring(with: часть.range) {
                case "{": глубина += 1
                case "}": глубина -= 1
                default:
                    if глубина == 0 && часть.range(at: 1).location != NSNotFound {
                        добавить(строка.substring(with: часть.range(at: 1)), путь)
                    }
                }
            }
        }

        func просмотреть(_ папка: String) throws {
            let путь = sdk.appendingPathComponent(папка)
            for имя in try файлы.contentsOfDirectory(atPath: путь.path) {
                let адрес = папка + "/" + имя
                if имя.hasSuffix(".swiftmodule") {
                    добавить(String(имя.dropLast(".swiftmodule".count)), адрес)
                } else if имя.hasSuffix(".modulemap") && !имя.contains("private") {
                    try прочитатьКарту(адрес)
                } else if имя.hasSuffix(".framework") {
                    добавить(String(имя.dropLast(".framework".count)), адрес)
                    for раздел in ["Modules", "Frameworks"] {
                        let вложение = адрес + "/" + раздел
                        if файлы.fileExists(atPath: sdk.appendingPathComponent(вложение).path) {
                            try просмотреть(вложение)
                        }
                    }
                }
            }
        }
        try просмотреть("System/Library/Frameworks")
        let системные = sdk.appendingPathComponent("System/Library")
        if try файлы.contentsOfDirectory(atPath: системные.path).contains("SubFrameworks") {
            try просмотреть("System/Library/SubFrameworks")
        }
        try просмотреть("usr/lib/swift")
        let заголовки = sdk.appendingPathComponent("usr/include")
        for путь in try файлы.subpathsOfDirectory(atPath: заголовки.path)
            where путь.hasSuffix(".modulemap") && !путь.contains("private") {
            try прочитатьКарту("usr/include/" + путь)
        }
        return список.map { Модуль(имя: $0.key, источники: $0.value.sorted()) }.sorted { $0.имя < $1.имя }
    }

    private struct РазмерГрафа: Decodable {
        enum Ключ: CodingKey { case symbols }
        let число: Int

        init(from декодер: any Decoder) throws {
            let объект = try декодер.container(keyedBy: Ключ.self)
            guard let число = try объект.nestedUnkeyedContainer(forKey: .symbols).count
            else { throw Отказ("Нет массива symbols") }
            self.число = число
        }
    }

    static func обойти(
        _ sdk: URL, цель: String, версия: String, выпускSDK: String? = nil, выход: URL, выбор: [String],
        извлечь: (String, URL) throws -> Int32
    ) throws -> Self {
        let файлы = FileManager.default
        let список = try найти(sdk)
        let имена = Set(список.map(\.имя))
        let группы = Dictionary(grouping: список, by: { $0.имя.lowercased() })
        let выбранные: Set<String>
        if выбор == ["--без-cxx"] {
            выбранные = Set(список.filter { модуль in
                модуль.источники.contains { !$0.hasPrefix("usr/include/c++/") }
            }.map(\.имя))
        } else {
            выбранные = выбор == ["--все"] ? имена : Set(выбор)
        }
        guard выбранные.isSubset(of: имена) else { throw Отказ("Неизвестные модули SDK") }

        try файлы.createDirectory(at: выход, withIntermediateDirectories: true)
        let замок = open(выход.appendingPathComponent(".lock").path, O_CREAT | O_RDWR | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard замок >= 0 else { throw Отказ("Не удалось открыть блокировку") }
        defer { close(замок) }
        guard flock(замок, LOCK_EX | LOCK_NB) == 0 else { throw Отказ("Каталог занят") }

        let путь = выход.appendingPathComponent("реестр.json")
        let декодер = JSONDecoder()
        var реестр = Self(цель: цель, версия: версия, выпускSDK: выпускSDK, модули: список)
        func сохранить() throws {
            try документJSON(реестр).write(to: путь, options: .atomic)
        }
        if файлы.fileExists(atPath: путь.path) {
            реестр = try декодер.decode(Self.self, from: Data(contentsOf: путь))
            guard реестр.цель == цель, реестр.версия == версия,
                  реестр.выпускSDK == nil || реестр.выпускSDK == выпускSDK,
                  реестр.модули.map(\.имя) == список.map(\.имя),
                  реестр.модули.map(\.источники) == список.map(\.источники)
            else { throw Отказ("Для другой версии SDK, цели или состава модулей нужен отдельный каталог") }
        } else { try сохранить() }

        for индекс in список.indices where выбранные.contains(список[индекс].имя) {
            var модуль = реестр.модули[индекс]
            guard модуль.статус == "ожидает" else { continue }
            let совпадения = группы[модуль.имя.lowercased(), default: []].count
            let имяПапки = совпадения > 1 ? "\(модуль.имя)-\(индекс)" : модуль.имя
            let папка = выход.appendingPathComponent(имяПапки)
            модуль.каталог = имяПапки
            реестр.модули[индекс] = модуль
            реестр.модули[индекс].статус = "начат"
            try сохранить()
            do {
                try файлы.createDirectory(at: папка, withIntermediateDirectories: false)
                модуль.код = try извлечь(модуль.имя, папка)
                for имя in try файлы.contentsOfDirectory(atPath: папка.path).sorted() where имя.hasSuffix(".symbols.json") {
                    let данные = try Data(contentsOf: папка.appendingPathComponent(имя), options: .mappedIfSafe)
                    модуль.графы[имя] = try декодер.decode(РазмерГрафа.self, from: данные).число
                }
                guard модуль.код == 0 else { throw Отказ("Ошибка извлечения") }
                guard !модуль.графы.isEmpty else { throw Отказ("Отсутствуют графы") }
                if модуль.графы.values.allSatisfy({ $0 == 0 }) {
                    модуль.статус = "пусто"
                } else if модуль.графы[модуль.имя + ".symbols.json"] == nil {
                    модуль.статус = "дополнительные-графы"
                } else {
                    модуль.статус = "получен"
                }
            } catch {
                модуль.статус = "ошибка"
                модуль.причина = String(describing: error)
            }
            реестр.модули[индекс] = модуль
            try сохранить()
        }
        return реестр
    }

    static func сводка(_ папка: URL) throws {
        struct Строка: Encodable {
            let модуль: Модуль
            var разбор: [String: ИтогГрафа] = [:]
            var ошибки: [String: String] = [:]
        }
        let данные = try Data(contentsOf: папка.appendingPathComponent("реестр.json"))
        let реестр = try JSONDecoder().decode(Self.self, from: данные)
        let версия = try ПлатформаApple(реестр.цель)
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        for модуль in реестр.модули {
            var строка = Строка(модуль: модуль)
            for (имя, число) in модуль.графы {
                do {
                    let граф = папка.appendingPathComponent(модуль.каталог ?? модуль.имя)
                        .appendingPathComponent(имя).resolvingSymlinksInPath()
                    let корень = папка.resolvingSymlinksInPath().pathComponents
                    guard граф.pathComponents.starts(with: корень),
                          граф.pathComponents.count == корень.count + 2,
                          имя.hasSuffix(".symbols.json") else { throw Отказ("Путь графа") }
                    let итог = try итогГрафа(Data(contentsOf: граф, options: .mappedIfSafe), версия: версия)
                    guard итог.виды.values.reduce(0, +) == число else { throw Отказ("Изменилось число объявлений") }
                    строка.разбор[имя] = итог
                } catch {
                    строка.ошибки[имя] = String(describing: error)
                }
            }
            try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(строка) + Data([10]))
        }
    }

    static func выполнить(_ пути: [String]) throws {
        guard пути.count >= 4 else {
            throw Отказ("фум-привязки --модули-sdk SDK цель каталог [имена модулей или --все]")
        }
        let платформа = try ПлатформаApple(пути[2])
        let sdk = URL(fileURLWithPath: пути[1]).resolvingSymlinksInPath()
        let выход = URL(fileURLWithPath: пути[3]).resolvingSymlinksInPath()
        let настройки = try Data(contentsOf: sdk.appendingPathComponent("SDKSettings.json"))
        try платформа.проверитьSDK(настройки)
        let версия = ХешSDK.байты(настройки).map { String(format: "%02x", $0) }.joined()
        let реестр = try обойти(sdk, цель: пути[2], версия: версия, выпускSDK: выпуск(настройки), выход: выход,
                                выбор: Array(пути.dropFirst(4))) { имя, папка in
            let журнал = папка.appendingPathComponent("диагностика.txt")
            try Data().write(to: журнал, options: .withoutOverwriting)
            let файл = try FileHandle(forWritingTo: журнал)
            defer { try? файл.close() }
            let процесс = Process()
            процесс.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
            настроитьКомпилятор(процесс, выход)
            процесс.arguments = ["swift-symbolgraph-extract", "-sdk", sdk.path, "-target", пути[2],
                                 "-minimum-access-level", "public", "-module-name", имя,
                                 "-module-cache-path", выход.appendingPathComponent(".cache").path,
                                 "-output-dir", папка.path]
            процесс.standardInput = FileHandle.nullDevice
            процесс.standardOutput = файл
            процесс.standardError = файл
            try процесс.run()
            процесс.waitUntilExit()
            return процесс.terminationReason == .exit ? процесс.terminationStatus : -процесс.terminationStatus
        }
        let итоги = Dictionary(grouping: реестр.модули, by: \.статус)
        for статус in итоги.keys.sorted() { print(статус, итоги[статус, default: []].count) }
    }
}
