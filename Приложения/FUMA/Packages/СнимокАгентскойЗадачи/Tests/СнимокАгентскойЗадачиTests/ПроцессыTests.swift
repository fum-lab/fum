import Foundation
import Testing
@testable import СнимокАгентскойЗадачи

func командаCLI(_ аргументы: [String]) throws -> (Int32, Data) {
    let тестовыйПакет = Bundle(for: ПроцессыTests.self).bundleURL
    let исполняемый = тестовыйПакет.deletingLastPathComponent().appendingPathComponent("снимок-задачи")
    let процесс = Process()
    процесс.executableURL = исполняемый
    процесс.arguments = аргументы
    let вывод = Pipe()
    процесс.standardOutput = вывод
    процесс.standardError = FileHandle.standardError
    try процесс.run()
    let данные = вывод.fileHandleForReading.readDataToEndOfFile()
    процесс.waitUntilExit()
    return (процесс.terminationStatus, данные)
}

@Suite
final class ПроцессыTests {
    @Test
    func testCLIПримерВерсионированИВоспроизводим() throws {
        let (код, данные) = try командаCLI(["пример"])
        #expect(код == 0)
        #expect(try данные == каноническийJSON(примерСценария()) + Data([10]))
        let кореньПакета = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        #expect(try данные == Data(contentsOf: кореньПакета.appendingPathComponent("Примеры/пять-сценариев.json")))
    }
    @Test
    func testНовыйПроцессЧитаетКонтейнерБезИсходногоВвода() throws {
        let корень = try временныйКорень()
        defer { try? FileManager.default.removeItem(at: корень) }
        let пример = примерСценария()
        let сценарий = Сценарий(задача: пример.задача, наблюдения: пример.наблюдения.map {
            изменить($0, исходныйФакт: $0.исходныйФакт.decomposedStringWithCanonicalMapping)
        })
        let вход = корень.appendingPathComponent("вход.json")
        try каноническийJSON(сценарий).write(to: вход)
        let (код, первый) = try командаCLI(["собрать", вход.path, корень.path, "json"])
        #expect(код == 0)
        try FileManager.default.removeItem(at: вход)
        let (кодВосстановления, второй) = try командаCLI(["восстановить", корень.path,
            сценарий.задача.поставщик, сценарий.задача.хост, сценарий.задача.идентификатор, "json"])
        #expect(кодВосстановления == 0)
        #expect(первый == второй)
        let снимок = try JSONDecoder().decode(Снимок.self, from: второй)
        #expect(снимок.наблюдения == сценарий.наблюдения)
        #expect(try каноническийJSON(снимок.наблюдения) == каноническийJSON(сценарий.наблюдения))
        #expect(снимок.последняяПодтверждённаяКорректировка == "исправление-1")
        #expect(снимок.операции.last?.подтверждение == nil)
        #expect(снимок.значение(.текущаяРабота).знание == .противоречие)
        #expect(снимок.значение(.текущаяРабота).кандидаты.allSatisfy { $0.устарело })
        #expect(снимок.проигнорированы == ["пример-17"])
        let (кодMarkdown, markdown) = try командаCLI(["восстановить", корень.path,
            сценарий.задача.поставщик, сценарий.задача.хост, сценарий.задача.идентификатор, "markdown"])
        #expect(кодMarkdown == 0)
        #expect(markdown == Data(try читаемыйMarkdown(снимок).utf8))
        #expect(String(decoding: markdown, as: UTF8.self).contains("НЕ ПОДТВЕРЖДЁН"))
    }
    @Test
    func testНеполныйВводНеСоздаётСегмент() throws {
        let корень = try временныйКорень()
        defer { try? FileManager.default.removeItem(at: корень) }
        let вход = корень.appendingPathComponent("неполный.json")
        try каноническийJSON(примерСценария()).dropLast().write(to: вход)
        let (код, вывод) = try командаCLI(["собрать", вход.path, корень.path, "json"])
        #expect(код != 0)
        #expect(вывод.isEmpty)
        #expect(!(FileManager.default.fileExists(atPath: корень.appendingPathComponent("сегмент.fumobs").path)))
    }
}
