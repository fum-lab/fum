import Testing
import Foundation
import АрхивныйСнимокЗадачи

@Suite
struct КомандаTests {
    func запустить(_ имя: String, _ аргументы: [String]) throws -> (Int32, Data, Data) {
        let каталогСборки = Bundle(for: МаркерПакетаПроверок.self).bundleURL.deletingLastPathComponent()
        let процесс = Process(); let выход = Pipe(); let ошибки = Pipe()
        процесс.executableURL = каталогСборки.appendingPathComponent(имя)
        процесс.arguments = аргументы; процесс.standardOutput = выход; процесс.standardError = ошибки
        try процесс.run()
        let данные = выход.fileHandleForReading.readDataToEndOfFile()
        let диагностика = ошибки.fileHandleForReading.readDataToEndOfFile()
        процесс.waitUntilExit()
        return (процесс.terminationStatus, данные, диагностика)
    }
    @Test
    func testКомандаJSONMarkdownИReplayБезИсходника() throws {
        let пример = try Фикстура(); defer { пример.убрать() }
        try пример.записать([мета(), контекст()])
        let (код, json, _) = try запустить("архивный-снимок", ["импорт", пример.источник.path, пример.архив.path, uuidФикстуры])
        #expect(код == 0)
        let результат = try JSONDecoder().decode(РезультатАрхива.self, from: json)
        #expect(результат.архив.граница.строки == 2)
        try FileManager.default.removeItem(at: пример.источник)
        let (replayКод, replay, _) = try запустить("архивный-снимок", ["replay", пример.архив.path, uuidФикстуры])
        #expect(replayКод == 0); #expect(replay == json)
        let (markdownКод, markdown, _) = try запустить("архивный-снимок", ["replay", пример.архив.path, uuidФикстуры, "--markdown"])
        #expect(markdownКод == 0)
        #expect(String(decoding: markdown, as: UTF8.self).contains("по состоянию прочитанного префикса"))
        #expect(String(decoding: markdown, as: UTF8.self).contains("неизвестны"))
        let (отказ, пусто, диагностика) = try запустить("архивный-снимок", ["импорт", пример.источник.path + "SECRET_PATH", пример.архив.path, uuidФикстуры])
        #expect(отказ == 2); #expect(пусто.isEmpty)
        #expect(!(String(decoding: диагностика, as: UTF8.self).contains("SECRET_PATH")))
    }
    @Test
    func testПрофильПроверяетРавенствоНаМалойСинтетике() throws {
        let пример = try Фикстура(); defer { пример.убрать() }
        let (код, данные, _) = try запустить("профиль-архивного-снимка", [пример.корень.appendingPathComponent("профиль").path, "1000000"])
        #expect(код == 0)
        let отчёт = try #require(JSONSerialization.jsonObject(with: данные) as? [String: Any])
        #expect((отчёт["одинаковыйРезультат"] as? Bool) == true)
        #expect((отчёт["байты"] as? Int) == 1_000_000)
        #expect(((отчёт["измерения"] as? [Any])?.count) == 4)
    }
    @Test
    func testПрофильСлужебныхОболочекПроходитНовыеТипы() throws {
        let пример = try Фикстура(); defer { пример.убрать() }
        let (код, данные, _) = try запустить("профиль-архивного-снимка", [пример.корень.appendingPathComponent("служебный-профиль").path, "1000000", "--служебные-оболочки"])
        #expect(код == 0)
        guard код == 0 else { return }
        let отчёт = try #require(JSONSerialization.jsonObject(with: данные) as? [String: Any])
        #expect((отчёт["одинаковыйРезультат"] as? Bool) == true)
        #expect((отчёт["источник"] as? String)?.contains("служебные оболочки") == true)
        #expect((отчёт["максимальнаяСтрока"] as? Int) == 262_144)
        let измерения = try #require(отчёт["измерения"] as? [[String: Any]])
        let стадии = try #require(измерения.first?["стадии"] as? [String: Any])
        #expect((try #require(стадии["разобраноСтрок"] as? Int)) >= 5)
    }

}
