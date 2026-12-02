import CryptoKit
import Foundation

// Запуск из корня. Обычный режим только читает файлы.
let заголовки = ["// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.","// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.","// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.","// @generated таблица.sh | Правьте таблицу вызовов или сценарий генерации."]
let группы = [
    [
        "Инструменты/генератор-привязок/Sources/ВладельцыСсылок.swift",
        "Инструменты/генератор-привязок/Sources/ИмпортыТипов.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиAPI.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиОкна.swift",
        "Приложения/FUMA/macOS/Sources/ИсполнениеОператора/ПривязкиБраузера.swift",
        "Приложения/FUMA/Симуляторы/Минимум.swift",
        "Приложения/FUMA/Симуляторы/ПривязкиAPI.swift"
    ],
    [
        "Приложения/FUMA/Симуляторы/apple-перевод.swift",
        "Приложения/FUMA/Симуляторы/linux-перевод.swift",
        "Приложения/FUMA/Привязки/окно-Codex/перевод.swift",
        "Приложения/FUMA/Привязки/Браузер/перевод.swift"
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
    ]
]
let корень = URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
let выпуск = корень.appendingPathComponent("Приложения/FUMA/Привязки")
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

for (номер, группа) in группы.enumerated() {
    for путь in группа {
        let файл = корень.appendingPathComponent(путь)
        _ = проверить(файл, номер, try прочитать(файл))
    }
}
let каталоги = try FileManager.default.contentsOfDirectory(atPath: выпуск.path).filter { $0.hasPrefix("arm64-apple-") }
guard !каталоги.isEmpty else { exit(1) }
for имя in каталоги.sorted() {
    let каталог = выпуск.appendingPathComponent(имя)
    let файлСумм = каталог.appendingPathComponent("SHA256SUMS")
    let исходные = try прочитать(файлСумм)
    var имена = Set(try FileManager.default.contentsOfDirectory(atPath: каталог.path).filter { $0.hasSuffix(".swift") })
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
for (файл, данные) in записи { try данные.write(to: файл, options: .atomic) }
print("Файлов Swift", число, "выпусков", каталоги.count, "записей", записи.count)
