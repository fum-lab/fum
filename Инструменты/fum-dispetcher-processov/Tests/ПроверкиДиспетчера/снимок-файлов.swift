import Foundation
import Testing
@testable import ПланировщикПроцессов

@Test func снимокФайловКарточки() throws {
    let fs = FileManager.default
    let base = fs.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(UUID().uuidString)
    try fs.createDirectory(at: base, withIntermediateDirectories: false)
    defer { try? fs.removeItem(at: base) }
    func git(_ args: String...) throws -> String {
        try Процедура.git(args, корень: base.path)
    }
    func write(_ path: String, _ text: String) throws {
        try Data(text.utf8).write(to: base.appendingPathComponent(path))
    }
    _ = try git("init", "-q")
    try write("a", "base")
    try write("deleted", "original")
    _ = try git("add", "deleted")
    _ = try git("add", "a")
    _ = try git("-c", "user.name=Test", "-c", "user.email=test@local", "commit", "-qm", "base")
    try write("a", "user")
    _ = try git("-c", "user.name=Test", "-c", "user.email=test@local", "stash", "push", "-q")
    let stash = try git("rev-parse","refs/stash")
    try fs.removeItem(at: base.appendingPathComponent("deleted"))
    try write("a", "stage")
    _ = try git("add", "a")
    try write("a", "work")
    let binary = Data([0, 255, 13, 10, 128])
    try binary.write(to: base.appendingPathComponent("b"))
    let before = try git("status", "--porcelain")
    let ref = "refs/fum/checkpoints/test/1"
    try СнимокФайлов.сохранить(["a","b","deleted"], корень: base.path, ссылка: ref)
    #expect(try git("show", ref + ":index-0") == "stage")
    #expect(try git("show", ref + ":work-0") == "work")
    #expect(try Процедура.байтыGit(["cat-file","blob",ref + ":work-1"], корень: base.path) == binary)
    #expect(try git("status", "--porcelain") == before)
    #expect(try git("show", ":a") == "stage")
    #expect(try git("rev-parse","refs/stash") == stash)
    #expect(try git("show", ref + ":index-2") == "original")
    #expect(try git("ls-tree", ref, "work-2").isEmpty)
    try write("a", "later")
    #expect(throws: (any Error).self) {
        try СнимокФайлов.сохранить(["a","b","deleted"], корень: base.path, ссылка: ref)
    }
    #expect(try git("show", ref + ":work-0") == "work")

    try fs.createSymbolicLink(atPath: base.appendingPathComponent("link").path, withDestinationPath: "a")
    #expect(throws: (any Error).self) {
        try СнимокФайлов.сохранить(["link"], корень: base.path, ссылка: ref + "-link")
    }
    let run = UUID()
    let key = "fumcheckpoint." + run.uuidString.lowercased() + ".paths"
    _ = try git("config", "--local", key, #"["a","b","deleted"]"#)
    let start = Планировщик(политика: .очередь)
    try JSONEncoder().encode(start).write(to: base.appendingPathComponent("начало.json"))
    try write("переходы.jsonl", "")
    func apply(_ call: СистемныйВызов, _ generation: UInt64) throws -> Планировщик {
        try ИсторияДиспетчера.выполнить(base.path, запрос: (call, generation), кореньДиалога: base.path)
    }
    _ = try apply(.создать(блок("one"), []), 0)
    _ = try apply(.создать(блок("two"), []), 1)
    _ = try apply(.диспетчеризовать, 2)
    _ = try apply(.начатьКоманду("one", run), 3)
    let switched = try apply(.переключить("two"), 4)
    #expect(switched.процессорныйСлот == "two")
    let prefix = "refs/fum/checkpoints/" + run.uuidString.lowercased()
    let saved = try git("for-each-ref", "--format=%(refname)", prefix).trimmingCharacters(in: .newlines)
    try #require(saved.hasPrefix(prefix + "/4-"))
    #expect(try git("show", saved + ":work-0") == "later")
    try fs.removeItem(at: base.appendingPathComponent("b"))
    try write("a", "conflict")
    #expect(throws: Отказ.конфликтСнимка) { try apply(.переключить("one"), 5) }
    #expect(try String(contentsOf: base.appendingPathComponent("a"), encoding: .utf8) == "conflict")
    #expect(!fs.fileExists(atPath: base.appendingPathComponent("b").path))
    try write("a", "later")
    _ = try git("add", "a")
    #expect(throws: Отказ.конфликтСнимка) { try apply(.переключить("one"), 5) }
    #expect(try git("show", ":a") == "later")
    try write("a", "stage")
    _ = try git("add", "a")
    try write("a", "later")
    let other = UUID()
    _ = try apply(.начатьКоманду("two", other), 5)
    let otherKey = "fumcheckpoint." + other.uuidString.lowercased() + ".paths"
    _ = try git("config","--local",otherKey,#"["../outside"]"#)
    #expect(throws: (any Error).self) { try apply(.переключить("one"), 6) }
    #expect(!fs.fileExists(atPath: base.appendingPathComponent("b").path))
    _ = try git("config","--local",otherKey,#"["b"]"#)
    _ = try apply(.переключить("one"), 6)
    #expect(try Data(contentsOf: base.appendingPathComponent("b")) == binary)
    #expect(try git("show", ":a") == "stage")
    #expect(try git("rev-parse","refs/stash") == stash)
    _ = try git("config", "--local", key, #"["../outside"]"#)
    #expect(throws: (any Error).self) {
        try apply(.прервать(блок("dialog", обработчик: true)), 7)
    }
    #expect(try ИсторияДиспетчера.выполнить(base.path).поколение == 7)
    _ = try git("config", "--local", key, #"["b"]"#)
    _ = try apply(.прервать(блок("dialog", обработчик: true)), 7)
    #expect(try git("for-each-ref","--format=%(refname)",prefix).split(separator: "\n").count == 2)
}

@Test func автоматическийОтборФайловКарточки() throws {
    let fs = FileManager.default
    let base = fs.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(UUID().uuidString)
    try fs.createDirectory(at: base.appendingPathComponent("src"), withIntermediateDirectories: true)
    defer { try? fs.removeItem(at: base) }
    func git(_ args: String...) throws -> String {
        try Процедура.git(args, корень: base.path)
    }
    func write(_ path: String, _ text: String) throws {
        try Data(text.utf8).write(to: base.appendingPathComponent(path))
    }
    _ = try git("init","-q")
    try write("src/a", "old")
    try write("src/b", "old")
    try write("src/c", "old")
    try write("src/d", "old")
    try write(".gitignore", "*.ignored\n")
    _ = try git("add", "src", ".gitignore")
    _ = try git("-c","user.name=Test","-c","user.email=test@local","commit","-qm","base")
    try write("src/a", "preexisting")
    try write("src/prior", "preexisting")
    let run = UUID()
    let prefix = "refs/fum/checkpoints/" + run.uuidString.lowercased()
    _ = try git("config","--local","fumcheckpoint.one.directories",#"["src"]"#)
    let start = Планировщик(политика: .очередь)
    try JSONEncoder().encode(start).write(to: base.appendingPathComponent("начало.json"))
    try write("переходы.jsonl", "")
    func apply(_ call: СистемныйВызов, _ generation: UInt64) throws {
        _ = try ИсторияДиспетчера.выполнить(base.path, запрос: (call, generation), кореньДиалога: base.path)
    }
    try apply(.создать(блок("one"), []), 0)
    try apply(.создать(блок("two"), []), 1)
    try apply(.диспетчеризовать, 2)
    let journal = base.appendingPathComponent("переходы.jsonl")
    let beforeStart = try Data(contentsOf: journal)
    try apply(.начатьКоманду("one", run), 3)
    let started = try Data(contentsOf: journal)
    try beforeStart.write(to: journal)
    try apply(.начатьКоманду("one", run), 3)
    #expect(try Data(contentsOf: journal) == started)
    try write("src/b", "work")
    try write("src/c", "stage")
    _ = try git("add","src/c")
    try fs.removeItem(at: base.appendingPathComponent("src/d"))
    try write("src/файл 1", "new")
    try write("src/x.ignored", "ignored")
    try write("outside", "other")
    try apply(.переключить("two"), 4)
    let switched = try Data(contentsOf: journal)
    try started.write(to: journal)
    try write("src/b", "diverged")
    #expect(throws: Отказ.конфликтСнимка) { try apply(.переключить("two"), 4) }
    #expect(try Data(contentsOf: journal) == started)
    try write("src/b", "work")
    try apply(.переключить("two"), 4)
    #expect(try Data(contentsOf: journal) == switched)
    let ref = try git("for-each-ref","--format=%(refname)",prefix).trimmingCharacters(in: .newlines)
    try #require(ref.hasPrefix(prefix + "/4-"))
    let manifest = try git("show",ref + ":manifest.json")
    let saved = try JSONDecoder().decode(СнимокФайлов.Описание.self, from: Data(manifest.utf8))
    #expect(saved.пути == ["src/b","src/c","src/d","src/файл 1"])
    try fs.removeItem(at: base.appendingPathComponent("src/файл 1"))
    try write("src/during-pause", "unrelated")
    try apply(.переключить("one"), 5)
    #expect(try String(contentsOf: base.appendingPathComponent("src/файл 1"), encoding: .utf8) == "new")
    try write("src/resumed", "ours")
    try apply(.переключить("two"), 6)
    let refs = try git("for-each-ref","--format=%(refname)",prefix).split(separator: "\n")
    let next = try #require(refs.first { $0.hasPrefix(prefix + "/6-") })
    let second = try git("show",String(next) + ":manifest.json")
    let again = try JSONDecoder().decode(СнимокФайлов.Описание.self, from: Data(second.utf8))
    #expect(again.пути == ["src/b","src/c","src/d","src/resumed","src/файл 1"])
}
