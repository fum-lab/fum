import Foundation
import Testing

private final class PaketProverok: NSObject {}

private func zapustitj(_ putj: String, _ argumentyi: [String], код: Int32 = 0, диагностика: Bool = false) throws -> String {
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
    if диагностика { process.standardError = vyvod }
    try process.run()
    let bajtyi = vyvod.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    try #require(process.terminationStatus == код)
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
    let быстрыйХод = UUID()
    let zadannyjZhurnal = """
    {"type":"session_meta","payload":{"id":"\(zadacha)"}}
    {"type":"turn_context","payload":{"turn_id":"\(khod)","model":"test-model","effort":"high"}}
    {"type":"turn_context","payload":{"turn_id":"\(быстрыйХод)","model":"test-model","effort":"low","service_tier":"priority"}}
    {"type":"turn_context","payload":{"turn_id":"\(drugojKhod)","model":"other-model"}}

    """
    try Data(zadannyjZhurnal.utf8).write(to: jsonl)
    let старый = katalog.appendingPathComponent("old.jsonl")
    try Data(zadannyjZhurnal.utf8).write(to: старый)
    try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(-21 * 86400)],
                                         ofItemAtPath: старый.path)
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
    let приёмник = katalog.appendingPathComponent("origin.git").path
    let путь = "Проверка.swift"
    let файл = katalog.appendingPathComponent(путь)
    for (текст, число) in [("/*\nimport XCTest\n*/\nlet s = \"import XCTest\"\nimport Testing", 0),
                           ("import class XCTest.XCTestCase", 1), ("import XCTest", 1)] {
        try Data(текст.utf8).write(to: файл)
        _ = try git("add", "--", путь)
        try Data("import Testing".utf8).write(to: файл)
        let отчёт = try zapustitj(binarnik, ["plan", korenj, путь], диагностика: true)
        #expect(отчёт.components(separatedBy: "Проверка.swift:1: warning: XCTest").count - 1 == число)
        #expect(отчёт.split(separator: "\n").count == 3 + 2 * число, Comment(rawValue: отчёт))
    }
    let приёмникПроверки = katalog.appendingPathComponent("lint.git").path
    let основа = try zapustitj(binarnik, ["plan", korenj, путь]).split(separator: "\n").map(String.init)
    _ = try zapustitj(binarnik, ["коммит-по-метаданным", korenj] + основа
        + ["рост", "live-model", "low", путь], код: 1)
    #expect(try git("rev-parse", "HEAD") == основа[1] + "\n")
    _ = try git("init", "--bare", "-q", приёмникПроверки)
    _ = try git("remote", "add", "origin", приёмникПроверки)
    _ = try git("switch", "-q", "-c", "codex/lint")
    let короткаяВетка = "refs/heads/codex/lint"
    _ = try zapustitj(binarnik, ["plan", korenj, путь], код: 1)
    _ = try zapustitj(binarnik, ["kommit", korenj, короткаяВетка, основа[1], основа[2],
                                "рост\n\nFUM-Warnings: +1 проверка совместимости", путь], код: 1)
    #expect(try git("rev-parse", короткаяВетка) == основа[1] + "\n")
    #expect(try git("ls-remote", "--heads", "origin", короткаяВетка).isEmpty)
    _ = try git("switch", "-q", "-c", "fum-lab/fum/codex/lint")
    _ = try git("config", "user.name", "Fixture")
    _ = try git("config", "user.email", "fixture@example.invalid")
    let планПроверки = try zapustitj(binarnik, ["plan", korenj, путь]).split(separator: "\n").map(String.init)
    let команда = ["kommit", korenj] + планПроверки
    for сообщение in ["рост", "рост\n\nFUM-Warnings: +1 ", "рост\n\nFUM-Warnings: +2 причина"] {
        _ = try zapustitj(binarnik, команда + [сообщение, путь], код: 1)
        #expect(try git("rev-parse", "HEAD") == планПроверки[1] + "\n")
    }
    _ = try zapustitj(binarnik, команда + ["рост\n\nFUM-Warnings: +1 проверка совместимости", путь])
    try Data("import XCTest\n// прежний импорт".utf8).write(to: файл)
    _ = try git("add", "--", путь)
    let прежний = try zapustitj(binarnik, ["plan", korenj, путь]).split(separator: "\n").map(String.init)
    _ = try zapustitj(binarnik, ["kommit", korenj] + прежний + ["без роста", путь])
    _ = try git("rm", "-f", "--", путь)
    let удаление = try zapustitj(binarnik, ["plan", korenj, путь]).split(separator: "\n").map(String.init)
    _ = try zapustitj(binarnik, ["kommit", korenj] + удаление + ["снижение", путь])
    _ = try git("switch", "-q", "fum-lab/fum/master")
    _ = try git("init", "--bare", "-q", приёмник)
    _ = try git("remote", "set-url", "origin", приёмник)
    let ветка = "refs/heads/fum-lab/fum/master"
    _ = try git("branch", "соседняя")
    _ = try git("-c", "user.name=Fixture", "-c", "user.email=test@example.invalid",
                "tag", "-a", "метка", "-m", "fixture")
    _ = try git("config", "push.followTags", "true")
    _ = try git("config", "remote.origin.mirror", "true")

    try podgotovitj("запрет обхода контекста")
    let планЗапрета = try zapustitj(binarnik, ["plan", korenj, imyaFajla])
        .split(separator: "\n").map(String.init)
    let диагностика = try zapustitj(binarnik, ["kommit", korenj] + планЗапрета
        + ["проверить запрет", imyaFajla], код: 1, диагностика: true)
    #expect(диагностика.contains("Обычный kommit запрещён"))
    #expect(try git("rev-parse", "HEAD") == планЗапрета[1] + "\n")
    #expect(try git("ls-remote", "--refs", приёмник).isEmpty)

    let длинныйЖурнал = katalog.appendingPathComponent("long.jsonl")
    let дополнение = "{\"type\":\"response_item\",\"payload\":{\"text\":\""
        + String(repeating: "a", count: 4 * 1024 * 1024) + "\"}}\n"
    try Data((zadannyjZhurnal + дополнение).utf8).write(to: длинныйЖурнал)
    let строгийОтказ = try zapustitj(binarnik, ["kommit-s-modelju", korenj] + планЗапрета
        + ["проверить отказ атрибуции", длинныйЖурнал.path, zadacha.uuidString, UUID().uuidString,
           "--требовать-модель", "--без-установки", imyaFajla], код: 1, диагностика: true)
    #expect(строгийОтказ.contains("turn-context-unavailable-in-tail"))
    #expect(try git("rev-parse", "HEAD") == планЗапрета[1] + "\n")
    #expect(try git("write-tree") == планЗапрета[2] + "\n")
    #expect(try git("ls-remote", "--refs", приёмник).isEmpty)

    let dannyyeGit = "|fixture@example.invalid|Fixture|fixture@example.invalid"
    let proverki: [(imya: String, parametry: [String])] = [
        ("FUM Codex [live-model; effort=low]", ["live-model", "low"]),
        ("FUM Codex [test-model; effort=high]", [jsonl.path, zadacha.uuidString, khod.uuidString]),
        ("FUM Codex [test-model; effort=low] (Fast)", [jsonl.path, zadacha.uuidString, быстрыйХод.uuidString]),
        ("FUM Codex [test-model; effort=high]", [длинныйЖурнал.path, zadacha.uuidString, khod.uuidString]),
        ("FUM Codex [other-model]", [jsonl.path, zadacha.uuidString, drugojKhod.uuidString]),
        ("FUM Codex", [старый.path, zadacha.uuidString, khod.uuidString]),
        ("FUM Codex", [jsonl.path, zadacha.uuidString, UUID().uuidString]),
        ("FUM Codex", [jsonl.path, UUID().uuidString, khod.uuidString]),
        ("FUM Codex", [katalog.appendingPathComponent("absent.jsonl").path, zadacha.uuidString, khod.uuidString]),
    ]
    for (nomer, proverka) in proverki.enumerated() {
        try podgotovitj("case \(nomer)")
        let plan = try zapustitj(binarnik, ["plan", korenj, imyaFajla]).split(separator: "\n").map(String.init)
        try #require(plan.count == 3)
        let komanda = proverka.parametry.count == 2 ? "коммит-по-метаданным" : "kommit-s-modelju"
        if proverka.parametry.count == 2 {
            for поля in [["bad\nname", "low"], ["live-model", ""]] {
                _ = try zapustitj(binarnik, [komanda, korenj] + plan + ["invalid"] + поля + [imyaFajla], код: 1)
                #expect(try git("rev-parse", "HEAD") == plan[1] + "\n")
            }
        }
        let строго = proverka.imya.hasPrefix("FUM Codex [") && proverka.parametry.count == 3
        let oid = try zapustitj(binarnik, [komanda, korenj] + plan + ["check model"]
            + proverka.parametry + (строго ? ["--требовать-модель", "--без-установки"] : []) + [imyaFajla])
        #expect(try git("rev-parse", "HEAD") == oid)
        #expect(try git("show", "-s", "--format=%an|%ae|%cn|%ce") == proverka.imya + dannyyeGit + "\n")
        let поля = try git("show", "-s", "--format=%(trailers:only,unfold)")
            .split(separator: "\n").map(String.init)
        let ожидаемые = [
            [длинныйЖурнал.path, zadacha.uuidString, khod.uuidString]:
                ["Codex-Turn-Context-Model: test-model", "Codex-Turn-Context-Effort: high"],
            [jsonl.path, zadacha.uuidString, khod.uuidString]:
                ["Codex-Turn-Context-Model: test-model", "Codex-Turn-Context-Effort: high"],
            [jsonl.path, zadacha.uuidString, быстрыйХод.uuidString]:
                ["Codex-Turn-Context-Model: test-model", "Codex-Turn-Context-Effort: low"],
            [jsonl.path, zadacha.uuidString, drugojKhod.uuidString]:
                ["Codex-Turn-Context-Model: other-model"]
        ]
        #expect(поля == (ожидаемые[proverka.parametry] ?? []))
        #expect(try git("ls-remote", "--refs", приёмник) == String(oid.dropLast()) + "\t" + ветка + "\n")
    }

    // Удалённая ветка принимает независимое продолжение от общей вершины.
    let опережающий = try git("-c", "user.name=Fixture", "-c", "user.email=test@example.invalid",
                              "commit-tree", "HEAD^{tree}", "-p", "HEAD", "-m", "remote")
        .trimmingCharacters(in: .newlines)
    _ = try git("push", "--no-follow-tags", приёмник, опережающий + ":" + ветка)
    func коммитСОтказом(_ сообщение: String) throws {
        try podgotovitj(сообщение)
        let план = try zapustitj(binarnik, ["plan", korenj, imyaFajla]).split(separator: "\n").map(String.init)
        let локальный = try zapustitj(binarnik, ["kommit-s-modelju", korenj] + план
            + [сообщение, старый.path, zadacha.uuidString, khod.uuidString, imyaFajla], код: 2)
        #expect(try git("rev-parse", "HEAD") == локальный)
        #expect(try git("show", "-s", "--format=%s", "HEAD") == сообщение + "\n")
    }
    try коммитСОтказом("отказ при расхождении")
    #expect(try git("ls-remote", "--refs", приёмник) == опережающий + "\t" + ветка + "\n")

    let второйПриёмник = katalog.appendingPathComponent("second.git").path
    _ = try git("init", "--bare", "-q", второйПриёмник)
    _ = try git("remote", "set-url", "--add", "--push", "origin", второйПриёмник)
    _ = try git("remote", "set-url", "--add", "--push", "origin", приёмник)
    let доДвухАдресов = try git("rev-parse", "HEAD")
    try podgotovitj("отказ при двух адресах")
    _ = try zapustitj(binarnik, ["plan", korenj, imyaFajla], код: 1)
    #expect(try git("rev-parse", "HEAD") == доДвухАдресов)
    #expect(try git("ls-remote", "--refs", второйПриёмник).isEmpty)
    #expect(try git("ls-remote", "--refs", приёмник) == опережающий + "\t" + ветка + "\n")

    // Приёмник принимает push, но скрывает ветку от независимого чтения.
    _ = try git("config", "--replace-all", "remote.origin.pushurl", второйПриёмник)
    _ = try git("-C", второйПриёмник, "config", "uploadpack.hideRefs", ветка)
    try коммитСОтказом("доставка требует сверки")
    #expect(try git("ls-remote", "--refs", второйПриёмник).isEmpty)
    #expect(try git("-C", второйПриёмник, "rev-parse", ветка) == git("rev-parse", "HEAD"))
}

@Test(arguments: ["fum-lab/fum/master", "fum-lab/fum"]) func слияниеТочногоПроверенногоДерева(имя: String) throws {
    let каталог = FileManager.default.temporaryDirectory.resolvingSymlinksInPath()
        .appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: каталог) }
    func git(_ аргументы: String...) throws -> String {
        try zapustitj("/usr/bin/git", ["-C", каталог.path, "-c", "core.hooksPath=/dev/null",
            "-c", "user.name=FUM Codex", "-c", "user.email=fixture@example.invalid"] + аргументы)
            .trimmingCharacters(in: .newlines)
    }
    let ветка = "refs/heads/" + имя
    let приёмник = каталог.appendingPathComponent("origin.git").path
    _ = try git("init", "-q", "-b", имя)
    _ = try git("config", "--local", "user.name", "Fixture")
    _ = try git("config", "--local", "user.email", "fixture@example.invalid")
    let корень = try git("rev-parse", "--show-toplevel")
    _ = try git("init", "--bare", "-q", приёмник)
    _ = try git("remote", "add", "origin", приёмник)
    let путь = "fixture.txt"
    let файл = каталог.appendingPathComponent(путь)
    try Data("основа\n".utf8).write(to: файл)
    _ = try git("add", "--", путь)
    _ = try git("commit", "-qm", "base")
    let основа = try git("rev-parse", "HEAD")
    try Data("проверенный кандидат\n".utf8).write(to: файл)
    _ = try git("add", "--", путь)
    let дерево = try git("write-tree")
    let кандидат = try git("commit-tree", дерево, "-p", основа, "-m", "candidate")
    let чужой = try git("commit-tree", дерево, "-m", "foreign")
    let другоеДерево = try git("commit-tree", "HEAD^{tree}", "-p", основа, "-m", "different tree")
    let журнал = каталог.appendingPathComponent("fixture.jsonl")
    let задача = UUID(), ход = UUID()
    try Data("""
    {"type":"session_meta","payload":{"id":"\(задача)"}}
    {"type":"turn_context","payload":{"turn_id":"\(ход)","model":"test-model","effort":"low"}}

    """.utf8).write(to: журнал)
    let инструмент = Bundle(for: PaketProverok.self).bundleURL.deletingLastPathComponent()
        .appendingPathComponent("fum-kommit").path
    let команда = ["слияние-с-моделью", корень, ветка, основа, дерево, "merge candidate",
                   журнал.path, задача.uuidString, ход.uuidString]
    for отказ in [основа, чужой, другоеДерево, String(кандидат.prefix(12))] {
        _ = try zapustitj(инструмент, команда + [отказ, путь], код: 1)
        #expect(try git("rev-parse", "HEAD") == основа)
        #expect(try git("ls-remote", "--refs", приёмник).isEmpty)
    }
    let сборки = каталог.appendingPathComponent("Приложения/FUMA/macOS/.build")
    try FileManager.default.createDirectory(at: сборки.appendingPathComponent("FUMA.app"),
                                            withIntermediateDirectories: true)
    let слияние = try zapustitj(инструмент, команда + [кандидат, "--без-установки", путь])
        .trimmingCharacters(in: .newlines)
    #expect(!FileManager.default.fileExists(
        atPath: сборки.appendingPathComponent("обновление-редактора.log").path))
    #expect(try git("rev-parse", "HEAD") == слияние)
    #expect(try git("show", "-s", "--format=%P", "HEAD") == "\(основа) \(кандидат)")
    #expect(try git("rev-parse", "HEAD^{tree}") == дерево)
    #expect(try git("show", "-s", "--format=%an", "HEAD") == "FUM Codex [test-model; effort=low]")
    #expect(try git("ls-remote", "--refs", приёмник) == "\(слияние)\t\(ветка)")
}

@Test func коммитВПространствеВетокИсполнителей() throws {
    let каталог = FileManager.default.temporaryDirectory.resolvingSymlinksInPath()
        .appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: каталог) }

    func git(_ аргументы: String...) throws -> String {
        try zapustitj("/usr/bin/git", ["-C", каталог.path, "-c", "core.hooksPath=/dev/null"] + аргументы)
            .trimmingCharacters(in: .newlines)
    }

    let ветка = "fum-lab/fum/codex/fuma-memory"
    let ref = "refs/heads/" + ветка
    let приёмник = каталог.appendingPathComponent("origin.git").path
    _ = try git("init", "-q", "-b", ветка)
    _ = try git("config", "user.name", "Fixture")
    _ = try git("config", "user.email", "fixture@example.invalid")
    _ = try git("init", "--bare", "-q", приёмник)
    _ = try git("remote", "add", "origin", приёмник)

    let путь = "fixture.txt"
    let файл = каталог.appendingPathComponent(путь)
    func подготовить(_ текст: String) throws {
        try Data(текст.utf8).write(to: файл)
        _ = try git("add", "--", путь)
    }

    try подготовить("previous")
    _ = try git("commit", "-qm", "previous")
    let предыдущий = try git("rev-parse", "HEAD")
    try подготовить("base")
    _ = try git("commit", "-qm", "base")
    let основа = try git("rev-parse", "HEAD")
    try подготовить("planned")
    let дерево = try git("write-tree")

    let инструмент = Bundle(for: PaketProverok.self).bundleURL.deletingLastPathComponent()
        .appendingPathComponent("fum-kommit").path
    let корень = try git("rev-parse", "--show-toplevel")
    let план = ["plan", корень, путь]
    _ = try git("remote", "set-url", "origin", "https://github.com/fum-lab/fum.git")
    _ = try git("switch", "-qc", "fum-lab/fum/bez-naznacheniya")
    _ = try zapustitj(инструмент, план, код: 1)
    _ = try git("remote", "set-url", "origin", "https://github.com/fork-node/notebook.git")
    _ = try git("switch", "-qc", "fork-node/notebook")
    _ = try git("switch", "-qc", "codex/fork-node/notebook/nested/work")
    #expect(try zapustitj(инструмент, план).hasPrefix("refs/heads/codex/fork-node/notebook/nested/work\n"))
    _ = try git("switch", "-qc", "codex/fork-node/notebook-other/work")
    _ = try zapustitj(инструмент, план, код: 1)
    _ = try git("switch", "-q", "fork-node/notebook")
    #expect(try zapustitj(инструмент, план).hasPrefix("refs/heads/fork-node/notebook\n"))
    _ = try git("switch", "-q", ветка)
    _ = try git("remote", "set-url", "origin", "https://github.com/fork-node/fum-laptop.git")
    _ = try zapustitj(инструмент, план, код: 1)
    _ = try git("switch", "-qc", "fork-node/fum-laptop/codex/nested/work")
    #expect(try zapustitj(инструмент, план).hasPrefix("refs/heads/fork-node/fum-laptop/codex/nested/work\n"))
    _ = try git("switch", "-qc", "fork-node/fum-laptop/master")
    #expect(try zapustitj(инструмент, план).hasPrefix("refs/heads/fork-node/fum-laptop/master\n"))
    _ = try git("remote", "set-url", "--push", "origin", "https://github.com/other/fum-laptop.git")
    _ = try zapustitj(инструмент, план, код: 1)
    _ = try git("config", "--unset-all", "remote.origin.pushurl")
    _ = try git("remote", "set-url", "origin", приёмник)
    _ = try git("switch", "-q", ветка)
    let соседняя = "fum-lab/fum/codex-other/fuma-memory"
    _ = try git("switch", "-qc", соседняя)
    _ = try zapustitj(инструмент, план, код: 1)
    _ = try git("switch", "-q", ветка)
    #expect(try zapustitj(инструмент, план) == "\(ref)\n\(основа)\n\(дерево)\n")

    func коммит(ref: String, основа: String, дерево: String, код: Int32) throws -> String {
        try zapustitj(инструмент, ["kommit", корень, ref, основа, дерево, "planned", путь], код: код)
            .trimmingCharacters(in: .newlines)
    }

    let другаяВетка = "fum-lab/fum/codex/other"
    _ = try git("branch", другаяВетка)
    _ = try коммит(ref: "refs/heads/" + другаяВетка, основа: основа, дерево: дерево, код: 1)
    _ = try коммит(ref: ref, основа: предыдущий, дерево: дерево, код: 1)
    try подготовить("changed index")
    _ = try коммит(ref: ref, основа: основа, дерево: дерево, код: 1)
    #expect(try git("symbolic-ref", "HEAD") == ref)
    #expect(try git("rev-parse", "HEAD") == основа)
    #expect(try git("ls-remote", "--refs", приёмник).isEmpty)

    try подготовить("planned")
    try Data("unstaged".utf8).write(to: файл)
    let результат = try коммит(ref: ref, основа: основа, дерево: дерево, код: 0)
    #expect(try git("rev-parse", ref) == результат)
    #expect(try git("rev-parse", другаяВетка) == основа)
    #expect(try git("rev-parse", "HEAD^") == основа)
    #expect(try git("rev-parse", "HEAD^{tree}") == дерево)
    #expect(try git("show", "HEAD:" + путь) == "planned")
    #expect(try Data(contentsOf: файл) == Data("unstaged".utf8))
    #expect(try git("ls-remote", "--refs", приёмник) == "\(результат)\t\(ref)")

    let задача = UUID(), ход = UUID(), другойХод = UUID()
    let журнал = каталог.appendingPathComponent("fixture.jsonl")
    let заголовок = """
    {"type":"session_meta","payload":{"id":"\(задача)"}}
    """
    let текущий = """
    {"type":"turn_context","payload":{"turn_id":"\(ход)","model":"fixture-model","effort":"low"}}
    """
    let старый = """
    {"type":"turn_context","payload":{"turn_id":"\(другойХод)","model":"old-model","effort":"high"}}
    """
    let безМодели = """
    {"type":"turn_context","payload":{"turn_id":"\(ход)","effort":"low"}}
    """
    let другой = """
    {"type":"turn_context","payload":{"turn_id":"\(ход)","model":"different-model","effort":"low"}}
    """
    let случаи: [(записи: [String], устарел: Bool, задача: UUID, подтверждён: Bool)] = [
        ([старый, текущий], false, задача, true),
        ([старый, текущий], true, задача, false),
        ([старый], false, задача, false),
        ([текущий], false, UUID(), false),
        ([безМодели], false, задача, false),
        ([текущий, другой], false, задача, false),
    ]
    for (номер, случай) in случаи.enumerated() {
        let записи = ([заголовок] + случай.записи).joined(separator: "\n") + "\n"
        try Data(записи.utf8).write(to: журнал)
        if случай.устарел {
            try FileManager.default.setAttributes(
                [.modificationDate: Date().addingTimeInterval(-3600)], ofItemAtPath: журнал.path
            )
        }
        try подготовить("case \(номер)")
        let планХода = try zapustitj(инструмент, план).split(separator: "\n").map(String.init)
        let oid = try zapustitj(инструмент, ["kommit-s-modelju", корень] + планХода
            + ["check model", журнал.path, случай.задача.uuidString, ход.uuidString, путь])
            .trimmingCharacters(in: .newlines)
        let автор = случай.подтверждён ? "FUM Codex [fixture-model; effort=low]" : "Fixture"
        #expect(try git("show", "-s", "--format=%an|%ae|%cn|%ce", oid)
                == "\(автор)|fixture@example.invalid|Fixture|fixture@example.invalid")
        let метки = случай.подтверждён
            ? "Codex-Turn-Context-Model: fixture-model\nCodex-Turn-Context-Effort: low"
            : ""
        #expect(try git("show", "-s", "--format=%(trailers:only,unfold)", oid) == метки)
        #expect(try git("ls-remote", "--refs", приёмник) == "\(oid)\t\(ref)")
    }
}

@Test func историяДиспетчераВИндексе() throws {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(UUID().uuidString)
    let dir = "корень/диспетчер/fuma"
    try fm.createDirectory(at: root.appendingPathComponent(dir), withIntermediateDirectories: true)
    defer { try? fm.removeItem(at: root) }
    let tool = Bundle(for: PaketProverok.self).bundleURL.deletingLastPathComponent()
        .appendingPathComponent("fum-kommit").path
    func git(_ args: String...) throws -> String {
        try zapustitj("/usr/bin/git", ["-C", root.path, "-c", "core.hooksPath=/dev/null"] + args)
    }
    _ = try git("init", "-q", "-b", "fum-lab/fum/master")
    _ = try git("-c", "user.name=Fixture", "-c", "user.email=test@example.invalid",
                "commit", "--allow-empty", "-qm", "base")
    let лог = dir + "/переходы.jsonl"
    let начало = dir + "/начало.json"
    let часть = dir + "/переходы-" + String(repeating: "a", count: 64) + ".jsonl"
    for путь in [лог, начало, часть, "код", "посторонний"] {
        try Data("{}\n".utf8).write(to: root.appendingPathComponent(путь))
    }
    _ = try git("add", "--", "код")
    let plan = ["plan", String(try git("rev-parse", "--show-toplevel").dropLast()), "код"]
    let индекс = try git("write-tree")
    let отказ = try zapustitj(tool, plan, код: 1, диагностика: true)
    #expect(отказ.contains(лог) && отказ.contains(начало) && отказ.contains(часть))
    #expect(try git("write-tree") == индекс)
    _ = try git("add", "--", лог, начало, часть)
    let полный = plan + [лог, начало, часть]
    _ = try zapustitj(tool, полный)
    try Data("{}\n{}\n".utf8).write(to: root.appendingPathComponent(лог))
    let хвост = try zapustitj(tool, полный, код: 1, диагностика: true)
    #expect(хвост.contains(лог))
}

@Test func послеСлиянияНаКороткойВетке() throws {
    let каталог = FileManager.default.temporaryDirectory.resolvingSymlinksInPath()
        .appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: каталог) }
    func git(_ параметры: String...) throws -> String {
        try zapustitj("/usr/bin/git", ["-C", каталог.path, "-c", "core.hooksPath=/dev/null",
            "-c", "user.name=GitHub", "-c", "user.email=merge@example.invalid"] + параметры)
            .trimmingCharacters(in: .newlines)
    }
    let инструмент = Bundle(for: PaketProverok.self).bundleURL.deletingLastPathComponent()
        .appendingPathComponent("fum-kommit").path
    _ = try git("init", "-q", "-b", "fum-lab/fum")
    let корень = try git("rev-parse", "--show-toplevel")
    let приёмник = каталог.appendingPathComponent("origin.git").path
    _ = try git("init", "--bare", "-q", приёмник)
    _ = try git("remote", "add", "origin", приёмник)
    _ = try git("commit", "--allow-empty", "-qm", "base")
    let дерево = try git("rev-parse", "HEAD^{tree}")
    let второй = try git("commit-tree", дерево, "-p", "HEAD", "-m", "topic")
    let слияние = try git("commit-tree", дерево, "-p", "HEAD", "-p", второй, "-m", "merge")
    _ = try git("update-ref", "HEAD", слияние, try git("rev-parse", "HEAD"))
    let путь = "fixture.txt"
    try Data("проверка".utf8).write(to: каталог.appendingPathComponent(путь))
    _ = try git("add", "--", путь)
    let план = try zapustitj(инструмент, ["plan", корень, путь]).split(separator: "\n").map(String.init)
    let команда = ["коммит-по-метаданным", корень] + план
        + ["после слияния", "fixture-model", "low", "--без-установки", путь]
    let проверка = ["проверить-коммиттера", корень]
    for ключ in ["user.name", "user.email"] {
        #expect(try zapustitj(инструмент, проверка, код: 1, диагностика: true).contains(ключ))
        let отказ = try zapustitj(инструмент, команда, код: 1, диагностика: true)
        #expect(отказ.contains(ключ))
        #expect(try git("rev-parse", "HEAD") == слияние)
        #expect(try git("ls-remote", "--heads", приёмник).isEmpty)
        _ = try git("config", "--local", ключ, ключ == "user.name" ? "Local" : "local@example.invalid")
    }
    #expect(try zapustitj(инструмент, проверка) == "FUM COMMITTER PASS\n")
    _ = try git("config", "--local", "--add", "user.email", "other@example.invalid")
    let отказДубля = try zapustitj(инструмент, проверка, код: 1, диагностика: true)
    #expect(отказДубля.contains("user.email") && !отказДубля.contains("@"))
    _ = try git("config", "--local", "--unset", "user.email", "^other@")
    #expect(try git("write-tree") == план[2])
    #expect(try git("rev-parse", "HEAD") == слияние)
    let oid = try zapustitj(инструмент, команда).trimmingCharacters(in: .newlines)
    #expect(try git("show", "-s", "--format=%an|%ae|%cn|%ce", oid)
        == "FUM Codex [fixture-model; effort=low]|local@example.invalid|Local|local@example.invalid")
    #expect(try git("rev-parse", "HEAD^") == слияние)
    #expect(try git("ls-remote", "--heads", приёмник) == "\(oid)\trefs/heads/fum-lab/fum")
}

@Test func сбойВыпускаПопадаетВСледующийКоммит() throws {
    let dir = FileManager.default.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: dir) }
    let bin = Bundle(for: PaketProverok.self).bundleURL.deletingLastPathComponent().appendingPathComponent("fum-kommit").path
    @discardableResult func git(_ args: String...) throws -> String {
        try zapustitj("/usr/bin/git", ["-C", dir.path, "-c", "core.hooksPath=/dev/null"] + args)
            .trimmingCharacters(in: .newlines)
    }
    try git("init", "-q", "-b", "fum-lab/fum/master")
    try git("config", "user.name", "Committer Fixture")
    try git("config", "user.email", "committer@example.invalid")
    try git("init", "--bare", "-q", "origin.git")
    try git("remote", "add", "origin", dir.appendingPathComponent("origin.git").path)
    try git("commit", "--allow-empty", "-qm", "base")
    let script = "Приложения/FUMA/macOS/script/собрать-приложение-редактора.sh"
    try FileManager.default.createDirectory(at: dir.appendingPathComponent(script).deletingLastPathComponent(), withIntermediateDirectories: true)
    var parent = try git("rev-parse", "HEAD")
    for (i, path) in [script, "note.txt"].enumerated() {
        try Data("exit 134\n".utf8).write(to: dir.appendingPathComponent(path))
        try git("add", "--", path)
        let root = try git("rev-parse", "--show-toplevel")
        let plan = try zapustitj(bin, ["plan", root, path]).split(separator: "\n").map(String.init)
        let вывод = try zapustitj(bin, ["коммит-по-метаданным", root] + plan +
            ["fixture", "live-model", "low", "--без-установки", path], код: 3, диагностика: true)
        #expect(вывод.contains("код 134"), Comment(rawValue: вывод))
        let sha = try #require(вывод.split(separator: "\n").map(String.init).first { $0.count == 40 && $0.allSatisfy(\.isHexDigit) })
        #expect(try git("rev-parse", "HEAD") == sha)
        #expect(try git("ls-remote", "origin", plan[0]) == sha + "\t" + plan[0])
        let message = try git("log", "-1", "--format=%B")
        #expect(message.contains("FUMA-Build-Failed: " + parent) == (i == 1))
        parent = sha
    }
}
