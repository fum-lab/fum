import Foundation
import Testing
@testable import FUMObservationJournal

@Suite
struct ЖурналНаблюденийTests {
    @Test
    func testДобавляетПолныеJSONLСтрокиИПовторяетИхПослеЧтения() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("fum-observation-journal-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let путь = root.appendingPathComponent("nested/events.jsonl")
        let журнал = ЖурналНаблюдений()
        try журнал.добавитьJSONСтроку(["type": "status", "value": 1], в: путь)
        try журнал.добавитьJSONСтроку(Data("{\"type\":\"focus\"}".utf8), в: путь)

        let строки = try String(contentsOf: путь, encoding: .utf8).split(separator: "\n")
        #expect(строки.count == 2)
        #expect(строки[0] == "{\"type\":\"status\",\"value\":1}")
        #expect(строки[1] == "{\"type\":\"focus\"}")
    }

    @Test
    func testОтклоняетОтносительныйПутьДоОткрытия() {
        #expect(throws: ОшибкаЖурналаНаблюдений.небезопасныйПуть) {
            try ЖурналНаблюдений().добавитьJSONСтроку(["type": "status"], в: URL(string: "events.jsonl")!)
        }
    }

    @Test
    func testСохраняетСхемуИИсточникВОднойПолнойСтроке() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("fum-observation-provenance-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let путь = root.appendingPathComponent("events.jsonl")
        try ЖурналНаблюдений().добавитьJSONСтроку([
            "schema": "fum.observation-event.1",
            "source": "fum-ax-vision-sense",
            "type": "state_initialized"
        ], в: путь)

        let строка = try String(contentsOf: путь, encoding: .utf8)
        #expect(
            строка ==
            "{\"schema\":\"fum.observation-event.1\",\"source\":\"fum-ax-vision-sense\",\"type\":\"state_initialized\"}\n"
        )
    }
}
