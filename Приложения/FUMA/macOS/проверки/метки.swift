import CryptoKit
import Foundation

// Запуск из корня. Обычный режим только читает файлы.
let заголовки = ["// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.","// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.","// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.","// @generated таблица.sh | Правьте таблицу вызовов или сценарий генерации.", "// @generated файлы.sh | Правьте выпуск SDK или сценарий генерации.", "// @generated FUMA | Правьте fuma/packages/шаг-планировщика/определение.json."]
let группы = [
    [
        "Инструменты/генератор-привязок/Sources/ВладельцыСсылок.swift",
        "Инструменты/генератор-привязок/Sources/ИмпортыТипов.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиAPI.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/КортежиSwift.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Последовательности.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ДанныеBase64.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/КодировкиСтрок.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/СловариFoundation.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/МножестваFoundation.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиОкна.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиБраузера.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Metal513.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Metal514.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПодключениеSDK.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиРастра.swift",
        "Приложения/FUMA/Привязки/UIKit/выборка.swift",
        "Приложения/FUMA/Привязки/CoreText/выборка.swift",
        "Приложения/FUMA/Симуляторы/Минимум.swift",
        "Приложения/FUMA/Симуляторы/ПривязкиAPI.swift"
    ],
    [
        "Приложения/FUMA/Симуляторы/apple-перевод.swift",
        "Приложения/FUMA/Привязки/Foundation/Base64/перевод.swift",
        "Приложения/FUMA/Привязки/Foundation/Encoding/перевод.swift",
        "Приложения/FUMA/Привязки/Foundation/Portable/перевод.swift",
        "Приложения/FUMA/Привязки/Accelerate/Values/перевод.swift",
        "Приложения/FUMA/Привязки/CoreHID/Values/перевод.swift",
        "Приложения/FUMA/Привязки/Foundation/Portable/Время/macOS/перевод.swift",
        "Приложения/FUMA/Привязки/Foundation/Portable/Время/перевод.swift",
        "Приложения/FUMA/Привязки/Foundation/Portable/Запись/перевод.swift",
        "Приложения/FUMA/Привязки/Foundation/Portable/Ресурс/перевод.swift",
        "Приложения/FUMA/Привязки/Foundation/Values/перевод.swift",
        "Приложения/FUMA/Привязки/Spatial/Values/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/Values/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/Integers/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/FullWidth/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/FullWidth/все-128.swift",
        "Приложения/FUMA/Привязки/Swift/Availability/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/Overloads/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/Overloads/все.swift",
        "Приложения/FUMA/Привязки/Swift/Identity/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/Exact/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/Conversions/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/Radix/перевод.swift",
        "Приложения/FUMA/Привязки/Swift/RadixFunctions/перевод.swift",
        "Приложения/FUMA/Привязки/UniformTypeIdentifiers/Values/перевод.swift",
        "Приложения/FUMA/Привязки/Vision/Values/перевод.swift",
        "Приложения/FUMA/Привязки/CoreGraphics/RawValue/перевод.swift",
        "Приложения/FUMA/Привязки/CoreText/RawValue/перевод.swift",
        "Приложения/FUMA/Привязки/ImageIO/RawValue/перевод.swift",
        "Приложения/FUMA/Привязки/Metal/RawValue/перевод.swift",
        "Приложения/FUMA/Привязки/ModelIO/RawValue/перевод.swift",
        "Приложения/FUMA/Привязки/QuartzCore/RawValue/перевод.swift",
        "Приложения/FUMA/Привязки/SpriteKit/RawValue/перевод.swift",
        "Приложения/FUMA/Симуляторы/linux-перевод.swift",
        "Приложения/FUMA/Привязки/окно-Codex/перевод.swift",
        "Приложения/FUMA/Привязки/Браузер/перевод.swift",
        "Приложения/FUMA/Привязки/CoreText/перевод.swift",
        "Приложения/FUMA/Привязки/UIKit/перевод.swift",
        "Приложения/FUMA/Привязки/iOS/перевод.swift",
        "Приложения/FUMA/Привязки/Metal/перевод.swift"
    ],
    [
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/VZ792.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/VZ793.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/VZ794.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/VZ795.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/VZ796.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/VZОснова.swift"
    ],
    [
        "Приложения/FUMA/Симуляторы/ЯдроAPI.swift"
    ],
    ["Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ФайлыAPI.swift"],
    ["Инструменты/fum-dispetcher-processov/Sources/ПланировщикПроцессов/шаг-FUMA.swift"]
]
let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
let выпуск = корень.appendingPathComponent("Приложения/FUMA/Привязки")
func git(_ аргументы: [String], пустойПоиск: Bool = false) throws -> String {
    let процесс = Process(), канал = Pipe()
    процесс.executableURL = URL(fileURLWithPath: "/usr/bin/git")
    процесс.arguments = ["-C", корень.path, "--literal-pathspecs"] + аргументы
    процесс.environment = ["PATH": "/usr/bin:/bin", "LC_ALL": "C", "GIT_OPTIONAL_LOCKS": "0",
        "GIT_NO_LAZY_FETCH": "1", "GIT_NO_REPLACE_OBJECTS": "1",
        "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_ATTR_NOSYSTEM": "1"]
    процесс.standardOutput = канал
    try процесс.run()
    let данные = try канал.fileHandleForReading.readToEnd() ?? Data()
    процесс.waitUntilExit()
    guard процесс.terminationReason == .exit,
          процесс.terminationStatus == 0 || (пустойПоиск && процесс.terminationStatus == 1 && данные.isEmpty),
          let текст = String(data: данные, encoding: .utf8) else { exit(1) }
    return текст
}

func доля(_ версия: String) throws {
    guard try git(["rev-parse", "--show-prefix"]) == "\n" else { exit(2) }
    let oid = try git(["rev-parse", "--verify", "--end-of-options", версия + "^{commit}"])
        .trimmingCharacters(in: .newlines)
    var размеры = [String: Int]()
    for запись in try git(["ls-tree", "-rlz", oid]).split(separator: "\0") {
        let поля = запись.split(separator: "\t", maxSplits: 1)
        guard поля.count == 2 else { exit(1) }
        let путь = String(поля[1])
        let атрибуты = поля[0].split(separator: " ")
        guard путь.hasSuffix(".swift"), ["100644","100755"].contains(атрибуты[0]) else { continue }
        guard атрибуты.count == 4, let размер = Int(атрибуты[3]), размеры[путь] == nil else { exit(1) }
        размеры[путь] = размер
    }
    let все = Set(размеры.keys)
    let открытые = все.filter { путь in
        путь == "Package.swift" || ["Инструменты/", "Приложения/", "Проекты/", "Прототипы/"].contains { путь.hasPrefix($0) }
    }.sorted()
    var отмечены = Set<String>()
    for начало in stride(from: 0, to: открытые.count, by: 128) {
        let пути = Array(открытые.dropFirst(начало).prefix(128))
        let вывод = try git(["grep", "--no-color", "--no-textconv", "-anHz", "-m", "1",
                             "-e", "^// @generated ", oid, "--"] + пути, пустойПоиск: true)
        var остаток = вывод[...]
        func взять(_ символ: Character) -> Substring {
            guard let конец = остаток.firstIndex(of: символ) else { exit(1) }
            let поле = остаток[..<конец]
            остаток = остаток[остаток.index(after: конец)...]
            return поле
        }
        while !остаток.isEmpty {
            let имя = взять("\0"), номер = взять("\0"), строка = взять("\n")
            guard имя.hasPrefix(oid + ":"), строка.hasPrefix("// @generated ") else { exit(1) }
            let путь = String(имя.dropFirst(oid.count + 1))
            guard пути.contains(путь) else { exit(1) }
            if номер == "1" { отмечены.insert(путь) }
        }
    }
    let sdk = все.filter {
        $0.hasPrefix("Приложения/FUMA/Привязки/arm64-apple-") ||
            $0.hasPrefix("Приложения/FUMA/Привязки/Библиотеки/")
    }
    func показать(_ имя: String, _ набор: Set<String>) {
        let часть = набор.intersection(отмечены)
        func байты(_ пути: Set<String>) -> Int { пути.reduce(0) { $0 + размеры[$1]! } }
        func процент(_ n: Int, _ d: Int) -> String {
            d == 0 ? "—" : String(format: "%.2f%%", Double(n) / Double(d) * 100)
        }
        print(имя, часть.count, набор.count, процент(часть.count, набор.count),
              байты(часть), байты(набор), процент(байты(часть), байты(набор)), separator: "\t")
    }
    print(oid, "Только метаданные", все.count - открытые.count)
    показать("Все", все)
    показать("Выпуски SDK", sdk)
    показать("Без выпусков SDK", все.subtracting(sdk))
    print("Без метки в открытых каталогах", открытые.count - отмечены.count)
    print("Всего без подтверждённой метки", все.count - отмечены.count)
}

if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--доля" {
    try доля(CommandLine.arguments[2])
    exit(0)
}

struct Библиотека: Decodable {
    let имя: String
    let суффикс: String
    var флаг: String { "FUMA_" + имя.uppercased() }
    var исходник: String { "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Привязки\(суффикс).swift" }
    var перевод: String { "Приложения/FUMA/Привязки/\(имя)/перевод.swift" }
    var определение: String { "fuma/packages/привязки-\(имя)/определение.json" }
}

let генерация = CommandLine.arguments.dropFirst().elementsEqual(["--библиотеки"])
let реестр = генерация ? FileHandle.standardInput.readDataToEndOfFile()
                       : try прочитать(выпуск.appendingPathComponent("библиотеки.json"))
guard let библиотеки = try? JSONDecoder().decode([Библиотека].self, from: реестр),
      !библиотеки.isEmpty else { exit(2) }
var пути = Set(группы.flatMap { $0 }.map { $0.lowercased() })
var подключение = "// @generated метки.swift --библиотеки | Правьте Приложения/FUMA/Привязки/библиотеки.json.\n"
подключение += "extension КаталогAPI {\n    mutating func подключитьБиблиотеки() {\n"
for б in библиотеки {
    guard б.имя.range(of: #"\A[a-z][a-z0-9]{0,63}\z"#, options: .regularExpression) != nil,
          б.суффикс.range(of: #"\A[A-Z][a-zA-Z0-9]{0,63}\z"#, options: .regularExpression) != nil,
          !["macos", "linux"].contains(б.имя),
          пути.insert(б.исходник.lowercased()).inserted,
          пути.insert(б.перевод.lowercased()).inserted else { exit(2) }
    подключение += "        #if \(б.флаг)\n        подключить\(б.суффикс)()\n        #endif\n"
}
подключение += "    }\n}\n"
if генерация {
    print(подключение, terminator: "")
    exit(0)
}

let миграция = CommandLine.arguments.dropFirst().elementsEqual(["--добавить"])
guard миграция || CommandLine.arguments.count == 1 else { exit(2) }
var число = 0
var записи = [(URL, Data)]()

func прочитать(_ файл: URL) throws -> Data {
    guard файл.resolvingSymlinksInPath().path == файл.path else { throw CocoaError(.fileReadNoPermission) }
    return try Data(contentsOf: файл)
}

@MainActor func проверить(_ файл: URL, _ номер: Int, _ данные: Data) -> Data {
    число += 1
    let метка = Data((заголовки[номер] + "\n").utf8)
    if данные.starts(with: метка) { return данные }
    guard миграция, !данные.starts(with: Data("// @generated".utf8)) else {
        print("Неверная метка", файл.path)
        exit(1)
    }
    let новые = метка + данные
    записи.append((файл, новые))
    return новые
}

func сумма(_ данные: Data) -> String {
    SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
}

let файлПодключения = корень.appendingPathComponent("Приложения/FUMA/macOS/Sources/ИсполнениеОператора/Библиотеки.swift")
guard try прочитать(файлПодключения) == Data(подключение.utf8) else {
    print("Устарело подключение библиотек")
    exit(1)
}
число += 1
for б in библиотеки {
    let метка = "// @generated FUMA | Правьте \(б.определение).\n"
    guard try !прочитать(корень.appendingPathComponent(б.определение)).isEmpty,
          try прочитать(корень.appendingPathComponent(б.исходник)).starts(with: метка.utf8),
          try прочитать(корень.appendingPathComponent(б.перевод)).starts(with: (заголовки[1] + "\n").utf8) else {
        print("Проверьте определение и метки библиотеки", б.имя)
        exit(1)
    }
    число += 2
}

// Точный состав и байты сверяет Коды/проверить.sh. Здесь проверяем метку
// каждого файла. Новые наборы всегда создаёт генератор, миграция их не меняет.
for (папка, префикс, обязательный, номер) in [
    ("macOS/Sources/ИсполнениеОператора", "Коды", "КодыSDK.swift", 0),
    ("Привязки/Коды/Образец", "", "main.swift", 0),
    ("Привязки/Коды/Перевод", "", "main.swift", 1)
] {
    let путь = корень.appendingPathComponent("Приложения/FUMA/" + папка)
    let имена = try FileManager.default.contentsOfDirectory(atPath: путь.path)
        .filter { $0.hasPrefix(префикс) && $0.hasSuffix(".swift") }
    guard имена.contains(обязательный) else { print("Нет", папка, обязательный); exit(1) }
    let метка = Data((заголовки[номер] + "\n").utf8)
    for имя in имена {
        guard try прочитать(путь.appendingPathComponent(имя)).starts(with: метка) else {
            print("Неверная метка", папка, имя)
            exit(1)
        }
        число += 1
    }
}

for (номер, группа) in группы.enumerated() {
    for путь in группа {
        let файл = корень.appendingPathComponent(путь)
        let данные: Data
        do { данные = try прочитать(файл) }
        catch {
            print("Не удалось прочитать файл для проверки метки", путь)
            exit(1)
        }
        _ = проверить(файл, номер, данные)
    }
}
let каталоги = try FileManager.default.contentsOfDirectory(atPath: выпуск.path).filter { $0.hasPrefix("arm64-apple-") }
guard !каталоги.isEmpty else { exit(1) }
var компактных = 0
for имя in каталоги.sorted() {
    let каталог = выпуск.appendingPathComponent(имя)
    let файлы = try FileManager.default.contentsOfDirectory(atPath: каталог.path)
    if файлы.contains("библиотека.tsv") {
        компактных += 1
        continue
    }
    let файлСумм = каталог.appendingPathComponent("SHA256SUMS")
    let исходные = try прочитать(файлСумм)
    var имена = Set(файлы.filter { $0.hasSuffix(".swift") })
    имена.insert("охват.tsv")
    var новые = ""
    for строка in String(decoding: исходные, as: UTF8.self).split(separator: "\n") {
        let поля = строка.components(separatedBy: "  ")
        guard поля.count == 2, имена.remove(поля[1]) != nil else { exit(1) }
        let файл = каталог.appendingPathComponent(поля[1])
        let данные = try прочитать(файл)
        guard сумма(данные) == поля[0] else { print("Неверная сумма", файл.path); exit(1) }
        let результат = файл.pathExtension == "swift" ? проверить(файл, 0, данные) : данные
        новые += сумма(результат) + "  " + поля[1] + "\n"
    }
    guard имена.isEmpty else { exit(1) }
    if Data(новые.utf8) != исходные {
        guard миграция else { exit(1) }
        записи.append((файлСумм, Data(новые.utf8)))
    }
}
if компактных > 0 || FileManager.default.fileExists(atPath: выпуск.appendingPathComponent("Библиотеки").path) {
    // Полные исходные части восстанавливает тот же генератор, который обслуживает потребителей SDK.
    let процесс = Process()
    процесс.executableURL = URL(fileURLWithPath: "/usr/bin/swift")
    процесс.currentDirectoryURL = корень
    процесс.arguments = ["run", "-c", "release", "--package-path", корень.path,
                         "фум-привязки", "--метки-библиотек-sdk", выпуск.path]
    процесс.environment = ["PATH": "/usr/bin:/bin", "LC_ALL": "C", "GIT_OPTIONAL_LOCKS": "0",
                           "GIT_NO_LAZY_FETCH": "1", "GIT_NO_REPLACE_OBJECTS": "1"]
    try процесс.run()
    процесс.waitUntilExit()
    guard процесс.terminationReason == .exit, процесс.terminationStatus == 0 else { exit(1) }
}
for (файл, данные) in записи { try данные.write(to: файл, options: .atomic) }
print("Отдельных файлов Swift", число, "выпусков", каталоги.count, "из них компактных", компактных, "записей", записи.count)
