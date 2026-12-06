import Darwin
import Foundation
import FUMStructuringOperatorMemory
import Testing
@testable import ИсполнениеОператора

@Test func командныйПереходГрафемСохраняетРесурсыПовтора() throws {
    let временный = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: временный, withIntermediateDirectories: false,
        attributes: [.posixPermissions: 0o700])
    defer { try? FileManager.default.removeItem(at: временный) }
    let физический = try #require(realpath(временный.path, nil))
    defer { free(физический) }
    let каталог = URL(fileURLWithPath: String(cString: физический))

    var корень = URL(fileURLWithPath: #filePath)
    for _ in 0..<6 { корень.deleteLastPathComponent() }
    let ресурсы = корень.appendingPathComponent("fuma/packages/правила-unicode")
    func прочитать(_ имя: String) throws -> Data {
        try Data(contentsOf: ресурсы.appendingPathComponent(имя))
    }
    func объект(_ данные: Data) throws -> [String: Any] {
        try #require(JSONSerialization.jsonObject(with: данные) as? [String: Any])
    }

    let источник = try прочитать("счёт-графем-до-перехода.json")
    let хэш = String(sha256Digest(источник).dropFirst("sha256:".count))
    let цель = "fuma-unicode-17.0.0-блочный"
    var программа = try объект(источник)
    var определение = try #require(программа["определение"] as? [String: Any])
    определение["версия"] = 8
    программа["определение"] = определение
    программа["семантика"] = цель
    программа["происхождение"] = ["sha256Источника": хэш,
        "исходнаяСемантика": "swift-character-6.4.4.3.6-macos-26C5056a", "целеваяСемантика": цель,
        "исходнаяВерсия": 7, "правило": "системный-в-блочный", "преобразование": "обновить-графемную-семантику@1"]

    let файлРезультата = каталог.appendingPathComponent("переход.json")
    let файлДоказательства = каталог.appendingPathComponent("доказательство.json")
    let файлВхода = каталог.appendingPathComponent("вход.json")
    try JSONSerialization.data(withJSONObject: ["программа": программа]).write(to: файлРезультата)
    try JSONEncoder().encode("\u{1019}\u{1039}\u{1018}\u{102C}\u{1037}").write(to: файлВхода)

    let преобразование = try прочитать("обновить-графемную-семантику.json")
    let граф = try прочитать("графемы.json")
    let таблицы = try прочитать("таблицы.json")
    func сохранитьДоказательство(_ байтыИсточника: Data) throws {
        try JSONSerialization.data(withJSONObject: [
            "источник": байтыИсточника.base64EncodedString(),
            "преобразование": преобразование.base64EncodedString(),
            "ресурсы": ["граф": граф.base64EncodedString(), "таблицы": таблицы.base64EncodedString()],
        ]).write(to: файлДоказательства)
    }
    let аргументы = ["--выполнить-оператор", "--определение", файлРезультата.path,
        "--вход", файлВхода.path, "--тип-входа", "текст", "--журнал", каталог.path,
        "--переход-графем", файлДоказательства.path]
    #expect(throws: ОшибкаКомандногоИсполнения.доказательствоПерехода) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: Array(аргументы.dropLast(2)))
    }
    let файлОбычногоОпределения = каталог.appendingPathComponent("обычное.json")
    var безДоказательства = Array(аргументы.dropLast(2))
    безДоказательства[2] = файлОбычногоОпределения.path
    for вариант in [источник, try JSONSerialization.data(withJSONObject: определение)] {
        try вариант.write(to: файлОбычногоОпределения)
        #expect(throws: ОшибкаКомандногоИсполнения.доказательствоПерехода) {
            try КомандноеИсполнениеОператора.выполнить(аргументы: безДоказательства)
        }
    }
    try сохранитьДоказательство(источник + Data([10]))
    #expect(throws: ОшибкаИсполнения.self) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: аргументы)
    }
    #expect(!FileManager.default.fileExists(atPath: каталог.appendingPathComponent("сегмент.fumobs").path))

    try сохранитьДоказательство(источник)
    var байтовыйВход = аргументы
    байтовыйВход[6] = "байты"
    #expect(throws: ОшибкаИсполнения.self) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: байтовыйВход)
    }
    let архив = каталог.appendingPathComponent("сегмент.fumobs")
    #expect(!FileManager.default.fileExists(atPath: архив.path))

    try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: каталог.path)
    #expect(throws: ОшибкаКомандногоИсполнения.приватныйКаталог) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: аргументы)
    }
    #expect(!FileManager.default.fileExists(atPath: архив.path))
    try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: каталог.path)

    let первый = try объект(КомандноеИсполнениеОператора.выполнить(аргументы: аргументы))
    let наблюдение = try #require(первый["наблюдение"] as? [String: Any])
    let результат = try #require(наблюдение["результат"] as? [String: Any])
    #expect(результат["значение"] as? String == "2")
    let квитанция = try #require(первый["квитанция"] as? [String: Any])
    let описание = try #require(квитанция["описание"] as? [String: Any])
    let идентификатор = try #require(описание["идентификатор"] as? String)
    let сохранённыйАрхив = try Data(contentsOf: архив)
    try Data("не JSON".utf8).write(to: файлВхода)
    #expect(throws: ОшибкаИсполнения.self) {
        try КомандноеИсполнениеОператора.выполнить(аргументы: аргументы)
    }
    #expect(try Data(contentsOf: архив) == сохранённыйАрхив)

    for файл in [файлРезультата, файлДоказательства, файлВхода] {
        try FileManager.default.removeItem(at: файл)
    }
    let второй = try объект(КомандноеИсполнениеОператора.выполнить(аргументы:
        ["--повторить-оператор", идентификатор, "--журнал", каталог.path]))
    let повтор = try #require(второй["наблюдение"] as? [String: Any])
    #expect(наблюдение["хэшНаблюдения"] as? String == повтор["хэшНаблюдения"] as? String)
}
