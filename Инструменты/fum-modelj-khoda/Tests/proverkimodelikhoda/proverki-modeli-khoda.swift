import Foundation
import Testing
import chteniyemodelikhoda

private let zadacha = UUID()
private let predydushchij = UUID()
private let khod = UUID()

private func zagolovok(_ id: UUID = zadacha) -> String {
    "{\"type\":\"session_meta\",\"payload\":{\"id\":\"\(id)\"}}\n"
}

private func kontekst(_ id: UUID, _ modelj: String, usiliye: String? = nil) -> String {
    let usiliye = usiliye.map { ",\"effort\":\"\($0)\"" } ?? ""
    return "{\"type\":\"turn_context\",\"payload\":{\"turn_id\":\"\(id)\",\"model\":\"\(modelj)\"\(usiliye)}}\n"
}

private func prochitatj(_ jsonl: String, ozhidayemayaZadacha: UUID = zadacha) throws -> ModeljKhoda.Atributy? {
    let katalog = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: katalog, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: katalog) }
    let fajl = katalog.appendingPathComponent("fixture.jsonl")
    try Data(jsonl.utf8).write(to: fajl)
    return try ModeljKhoda.prochitatj(putj: fajl.path, zadacha: ozhidayemayaZadacha, khod: khod)
}

@Test func tochnyyeKhodIZadacha() throws {
    let vkhod = zagolovok() + kontekst(predydushchij, "older") + kontekst(khod, "actual-model")
        + kontekst(UUID(), "newer-but-unrelated")
    #expect(try prochitatj(vkhod)?.modelj == "actual-model")
    #expect(try prochitatj(vkhod, ozhidayemayaZadacha: UUID()) == nil)
    #expect(try prochitatj(zagolovok() + kontekst(predydushchij, "older")) == nil)
}

@Test func nepolnyyeIProtivorechivyyeVkhodyi() throws {
    #expect(try prochitatj(zagolovok() + kontekst(khod, "model") + "{") == nil)
    #expect(try prochitatj(zagolovok() + kontekst(khod, "first") + kontekst(khod, "second")) == nil)
    #expect(try prochitatj(zagolovok() + kontekst(khod, "invalid model")) == nil)
    #expect(try prochitatj(zagolovok() + kontekst(khod, "UNKNOWN")) == nil)
    #expect(try prochitatj(zagolovok() + zagolovok() + kontekst(khod, "model")) == nil)
}

@Test func khvostNeIspoljzuyetStaryijKhod() throws {
    let zapolnitelj = "{\"type\":\"event_msg\",\"payload\":\"" + String(repeating: "x", count: 8192) + "\"}\n"
    let promezhutok = String(repeating: zapolnitelj, count: 145)
    #expect(try prochitatj(zagolovok() + kontekst(khod, "long-turn", usiliye: "low") + promezhutok)?.imyaAvtora
            == "FUM Codex [long-turn; effort=low]")
    let sverkhPredela = String(repeating: zapolnitelj, count: 520)
    #expect(try prochitatj(zagolovok() + kontekst(khod, "outside-budget") + sverkhPredela) == nil)
    #expect(try prochitatj(zagolovok() + promezhutok + kontekst(khod, "within-budget"))?.modelj == "within-budget")
}

@Test func podtverzhdyonnoyeUsiliyeTochnogoKhoda() throws {
    let modelj = "actual-model"
    let zapisj = kontekst(khod, modelj, usiliye: "high")
    #expect(try prochitatj(zagolovok() + zapisj + kontekst(predydushchij, modelj, usiliye: "low"))?.usiliye == "high")
    #expect(try prochitatj(zagolovok() + zapisj + kontekst(khod, modelj, usiliye: "low") + zapisj)?.usiliye == nil)
    #expect(try prochitatj(zagolovok() + kontekst(khod, modelj, usiliye: "not valid"))?.imyaAvtora == "FUM Codex [actual-model]")
}

@Test func свежестьОтносительноХода() throws {
    let ход = try #require(UUID(uuidString: "00000000-03e8-7000-8000-000000000000"))
    let файл = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: файл) }
    try Data((zagolovok() + kontekst(ход, "actual")).utf8).write(to: файл)
    var причина = ""
    func читать(_ время: TimeInterval, сейчас: TimeInterval? = nil) throws -> String? {
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: время)],
                                              ofItemAtPath: файл.path)
        return try ModeljKhoda.prochitatj(putj: файл.path, zadacha: zadacha, khod: ход,
                                         сейчас: сейчас.map { Date(timeIntervalSince1970: $0) },
                                         diagnostika: { причина = $0 })?.modelj
    }
    #expect(try читать(0.999) == nil)
    #expect(причина == "file-predates-turn")
    #expect(try читать(1) == "actual")
    #expect(try читать(1, сейчас: 301) == "actual")
    #expect(try читать(1, сейчас: 302) == nil)
    #expect(причина == "file-stale")
    #expect(try читать(2, сейчас: 1) == nil)
    #expect(причина == "file-in-future")
    try Data((zagolovok() + kontekst(UUID(), "other")).utf8).write(to: файл)
    #expect(try читать(2) == nil)
    #expect(причина == "turn-context-unavailable-in-tail")
}

@Test func границаЧтенияКонтекста() throws {
    let начало = kontekst(khod, "first", usiliye: "low")
    let конец = kontekst(khod, "second")
    func хвост(_ длина: Int, _ последняя: String) -> String {
        let строка = "{\"type\":\"event_msg\"}\n"
        let остаток = длина - начало.utf8.count - последняя.utf8.count - строка.utf8.count
        return начало + String(repeating: " ", count: остаток) + строка + последняя
    }
    let полный = хвост(4 * 1024 * 1024, "")
    #expect(try prochitatj(zagolovok() + полный)?.modelj == "first")
    // Сдвиг даже на байт за предел окна исключает первую запись.
    #expect(try prochitatj(zagolovok() + полный + "\n") == nil)
    #expect(try prochitatj(zagolovok() + "x" + полный) == nil)
    for длина in [1024 * 1024, 2 * 1024 * 1024, 4 * 1024 * 1024] {
        #expect(try prochitatj(zagolovok() + хвост(длина, конец)) == nil)
    }
}
