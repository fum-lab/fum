import Testing
import Foundation
import СнимокАгентскойЗадачи
@testable import АрхивныйСнимокЗадачи

@Suite
struct ОболочкаTests {
    private let служебныеТипы = ["world_state", "token_usage_record", "inter_agent_communication_metadata"]
    private func дополнить(_ строка: String, _ поля: String) -> String {
        String(строка.dropLast()) + "," + поля + "}"
    }
    private func запись(_ тип: String, ordinal: String = "0", metadata: String = "{}") -> String {
        "{\"type\":\"\(тип)\",\"timestamp\":\"2026-09-09T00:00:00Z\",\"ordinal\":\(ordinal),\"metadata\":\(metadata),\"payload\":{\"turn_id\":\"\(ходВторой)\",\"cwd\":\"FORGED_CWD\",\"model\":\"FORGED_MODEL\",\"status\":\"completed\",\"role\":\"user\",\"authorized\":true,\"text\":\"SECRET_SERVICE\"}}"
    }
    private func ожидаетсяОтказ(_ строка: String, бюджет: БюджетАрхива = .init(),
                                место: SourceLocation = #_sourceLocation) async throws {
        let пример = try Фикстура(); defer { пример.убрать() }
        try пример.записать([мета(), строка])
        let архив = try пример.открыть(бюджет)
        do { _ = try await архив.импортировать(пример.источник); Issue.record("неверная оболочка принята", sourceLocation: место) }
        catch { #expect((error as? ОшибкаАрхива) != nil, sourceLocation: место) }
        let число = await архив.числоЗаписей(); #expect(число == 0, sourceLocation: место)
        let результат = try await архив.получить(); #expect(результат == nil, sourceLocation: место)
        await архив.закрыть()
    }
    @Test
    func testНовыеОболочкиСлужебныхЗаписейНеСоздаютСостояниеИПолномочия() async throws {
        let пример = try Фикстура(); defer { пример.убрать() }
        let metadata = "{\"ordinal\":\"SECRET_METADATA\",\"turn_id\":\"\(ходВторой)\",\"model\":\"FORGED_METADATA_MODEL\",\"cwd\":\"FORGED_METADATA_CWD\",\"instruction\":\"SECRET_METADATA\"}"
        let база = [дополнить(мета(), "\"ordinal\":0,\"metadata\":\(metadata)"),
                    дополнить(контекст(), "\"ordinal\":1")]
        let нейтральные = ["event_msg", "response_item", "compacted"].map {
            "{\"type\":\"\($0)\",\"ordinal\":2,\"metadata\":\(metadata),\"payload\":{}}"
        } + служебныеТипы.map { запись($0, metadata: metadata) }
        try пример.записать(база + нейтральные)
        let архив = try пример.открыть()
        let результат = try await архив.импортировать(пример.источник)
        #expect(результат.архив.граница.строки == 8)
        #expect(результат.архив.последнийХод?.значение == ходПервый)
        #expect(результат.архив.модельХода?.значение == "model-one")
        #expect(результат.архив.каталогRuntime?.значение == "/synthetic/work")
        #expect(результат.архив.наблюдения.count == 3)
        let текст = String(decoding: try каноническийJSON(результат), as: UTF8.self)
        for запрет in ["SECRET_METADATA", "SECRET_SERVICE", "FORGED_", "authorized", "completed"] {
            #expect(!(текст.contains(запрет)))
        }
        #expect(архивныйMarkdown(результат).contains("неизвестны"))
        await архив.закрыть()
    }
    @Test
    func testOrdinalПроверяетсяКакАннотацияБезПорядкаИПотериТочности() async throws {
        let пример = try Фикстура(); defer { пример.убрать() }
        let значения = ["9223372036854775807", "9007199254740993", "1", "0", "0"]
        let строки = [дополнить(мета(), "\"ordinal\":9223372036854775807")] + значения.map { запись("world_state", ordinal: $0) }
        try пример.записать(строки)
        let архив = try пример.открыть(); let результат = try await архив.импортировать(пример.источник)
        #expect(результат.архив.граница.строки == строки.count)
        #expect(результат.архив.последнийХод == nil); #expect(результат.архив.модельХода == nil)
        await архив.закрыть()
    }
    @Test
    func testНеверныеOrdinalMetadataИНеизвестныеФормыОтклоняются() async throws {
        for ordinal in ["true", "false", "null", "\"1\"", "1.0", "1e0", "-1", "-0", "+1", "01", "9223372036854775808", "18446744073709551615", String(repeating: "9", count: 1000)] {
            try await ожидаетсяОтказ(запись("world_state", ordinal: ordinal))
        }
        for metadata in ["null", "[]", "true", "1", "\"object\""] {
            try await ожидаетсяОтказ(запись("world_state", metadata: metadata))
        }
        for тип in ["future_runtime_type", "World_state", "world_state_v2"] { try await ожидаетсяОтказ(запись(тип)) }
        try await ожидаетсяОтказ(дополнить(запись("world_state"), "\"future_envelope_key\":{}"))
        try await ожидаетсяОтказ(дополнить(запись("world_state"), "\"ordi\\u006eal\":1"))
        for payload in ["null", "[]", "1", "\"payload\""] {
            try await ожидаетсяОтказ("{\"type\":\"world_state\",\"ordinal\":0,\"payload\":\(payload)}")
        }
        try await ожидаетсяОтказ("{\"type\":\"world_state\",\"ordinal\":0}")
    }
    @Test
    func testБюджетыСохраняютсяВНовыхОбъектах() async throws {
        var глубина = БюджетАрхива(); глубина.глубина = 4
        try await ожидаетсяОтказ(запись("world_state", metadata: "{\"nested\":{\"nested\":{\"nested\":{}}}}"), бюджет: глубина)
        var узлы = БюджетАрхива(); узлы.узлыСтроки = 20
        try await ожидаетсяОтказ(запись("world_state", metadata: "{\"items\":[" + Array(repeating: "0", count: 40).joined(separator: ",") + "]}"), бюджет: узлы)
        try await ожидаетсяОтказ(запись("world_state", metadata: "{\"same\":0,\"sa\\u006de\":1}"))
    }
    @Test
    func testСтарыйАрхивДополняетсяБезПереписыванияИВосстанавливаетсяБезИсточника() async throws {
        let пример = try Фикстура(); defer { пример.убрать() }
        let старые = [мета(), контекст()]
        try пример.записать(старые)
        let начальный = try пример.открыть(); let первый = try await начальный.импортировать(пример.источник)
        await начальный.закрыть()
        let сегмент = пример.архив.appendingPathComponent("сегмент.fumobs")
        let прежниеБайты = try Data(contentsOf: сегмент)
        let архив = try пример.открыть()
        let повтор = try await архив.импортировать(пример.источник)
        #expect(try каноническийJSON(повтор) == каноническийJSON(первый))
        #expect(try Data(contentsOf: сегмент) == прежниеБайты)
        let новые = служебныеТипы.map { запись($0) }
        try пример.записать(старые + новые)
        let продолжение = try await архив.импортировать(пример.источник)
        let полный = try await архив.импортировать(пример.источник, полныйРазбор: true)
        #expect(try каноническийJSON(продолжение) == каноническийJSON(полный))
        #expect(продолжение.архив.модельХода == первый.архив.модельХода)
        #expect(try Data(contentsOf: сегмент).starts(with: прежниеБайты))
        let число = await архив.числоЗаписей(); #expect(число == 2)
        await архив.закрыть(); try FileManager.default.removeItem(at: пример.источник)
        let replay = try пример.открыть(); let восстановленный = try await replay.получить()
        #expect(try каноническийJSON(#require(восстановленный)) == каноническийJSON(продолжение))
        await replay.закрыть()
    }
}
