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
    #expect(try prochitatj(zagolovok() + kontekst(khod, "outside-budget") + promezhutok) == nil)
    #expect(try prochitatj(zagolovok() + promezhutok + kontekst(khod, "within-budget"))?.modelj == "within-budget")
}

@Test func podtverzhdyonnoyeUsiliyeTochnogoKhoda() throws {
    let modelj = "actual-model"
    let zapisj = kontekst(khod, modelj, usiliye: "high")
    #expect(try prochitatj(zagolovok() + zapisj + kontekst(predydushchij, modelj, usiliye: "low"))?.usiliye == "high")
    #expect(try prochitatj(zagolovok() + zapisj + kontekst(khod, modelj, usiliye: "low") + zapisj)?.usiliye == nil)
    #expect(try prochitatj(zagolovok() + kontekst(khod, modelj, usiliye: "not valid"))?.imyaAvtora == "FUM Codex [actual-model]")
}
