import Foundation
import Testing

private final class PaketProverok: NSObject {}

private func zapustitj(_ putj: String, _ argumentyi: [String]) throws -> String {
    let process = Process()
    let vyvod = Pipe()
    process.executableURL = URL(fileURLWithPath: putj)
    process.arguments = argumentyi
    process.environment = [
        "PATH": "/usr/bin:/bin", "LC_ALL": "C", "GIT_OPTIONAL_LOCKS": "0",
        "GIT_NO_LAZY_FETCH": "1", "GIT_NO_REPLACE_OBJECTS": "1",
        "GIT_CONFIG_NOSYSTEM": "1", "GIT_CONFIG_GLOBAL": "/dev/null", "GIT_ATTR_NOSYSTEM": "1",
    ]
    process.standardInput = FileHandle.nullDevice
    process.standardOutput = vyvod
    try process.run()
    let bajtyi = vyvod.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    try #require(process.terminationStatus == 0)
    return String(decoding: bajtyi, as: UTF8.self)
}

@Test func modeljTochnogoKhodaVAvtoreGit() throws {
    let katalog = FileManager.default.temporaryDirectory.resolvingSymlinksInPath()
        .appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: katalog, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: katalog) }
    let imyaFajla = "fixture.txt"
    let fajl = katalog.appendingPathComponent(imyaFajla)
    let jsonl = katalog.appendingPathComponent("fixture.jsonl")
    let zadacha = UUID()
    let khod = UUID()
    let drugojKhod = UUID()
    let zadannyjZhurnal = """
    {"type":"session_meta","payload":{"id":"\(zadacha)"}}
    {"type":"turn_context","payload":{"turn_id":"\(khod)","model":"test-model","effort":"high"}}
    {"type":"turn_context","payload":{"turn_id":"\(drugojKhod)","model":"other-model"}}

    """
    try Data(zadannyjZhurnal.utf8).write(to: jsonl)
    let binarnik = Bundle(for: PaketProverok.self).bundleURL.deletingLastPathComponent()
        .appendingPathComponent("fum-kommit").path
    try #require(FileManager.default.isExecutableFile(atPath: binarnik))
    func git(_ argumentyi: String...) throws -> String {
        try zapustitj("/usr/bin/git", ["-C", katalog.path, "-c", "core.hooksPath=/dev/null"] + argumentyi)
    }
    _ = try git("init", "-q", "-b", "fum-lab/fum/master")
    let korenj = String(try git("rev-parse", "--show-toplevel").dropLast())

    func podgotovitj(_ tekst: String) throws {
        try Data("\(tekst)\n".utf8).write(to: fajl)
        _ = try git("add", "--", imyaFajla)
    }

    try podgotovitj("base")
    _ = try git("-c", "commit.gpgsign=false", "-c", "user.name=Committer Fixture",
        "-c", "user.email=committer@example.invalid", "commit", "-qm", "base",
        "--author=FUM Codex [historical-model] <author@example.invalid>")

    let dannyyeGit = "|author@example.invalid|Committer Fixture|committer@example.invalid"
    let proverki: [(imya: String, parametry: [String])] = [
        ("FUM Codex [test-model; effort=high]", [jsonl.path, zadacha.uuidString, khod.uuidString]),
        ("FUM Codex [other-model]", [jsonl.path, zadacha.uuidString, drugojKhod.uuidString]),
        ("FUM Codex", [jsonl.path, zadacha.uuidString, UUID().uuidString]),
        ("FUM Codex", [jsonl.path, UUID().uuidString, khod.uuidString]),
        ("FUM Codex", [katalog.appendingPathComponent("absent.jsonl").path, zadacha.uuidString, khod.uuidString]),
        ("FUM Codex", []),
    ]
    for (nomer, proverka) in proverki.enumerated() {
        try podgotovitj("case \(nomer)")
        let plan = try zapustitj(binarnik, ["plan", korenj, imyaFajla]).split(separator: "\n").map(String.init)
        try #require(plan.count == 3)
        let komanda = proverka.parametry.isEmpty ? "kommit" : "kommit-s-modelju"
        let oid = try zapustitj(binarnik, [komanda, korenj] + plan + ["check model"]
            + proverka.parametry + [imyaFajla])
        #expect(try git("rev-parse", "HEAD") == oid)
        #expect(try git("show", "-s", "--format=%an|%ae|%cn|%ce") == proverka.imya + dannyyeGit + "\n")
    }
}
