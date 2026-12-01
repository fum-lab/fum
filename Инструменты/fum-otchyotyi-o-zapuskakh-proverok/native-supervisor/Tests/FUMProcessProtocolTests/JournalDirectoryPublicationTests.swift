#if canImport(Darwin)
import Darwin
import Foundation
import Testing
import FUMProcessProtocol

@Test func публикацияПодготовленнойПапкиНеЗаменяетКонкурента() async throws {
    let (корень, родитель) = try создатьСтендПубликации()
    defer {
        _ = close(родитель)
        try? FileManager.default.removeItem(at: корень)
    }
    let имена = [".fum-журнал-первый", ".fum-журнал-второй"]
    let открытые = try имена.map { имя in try подготовитьПапку(имя, в: корень) }
    defer { for fd in открытые { _ = close(fd) } }

    let итог = "2026-11-26_06-00-00_MSK_проверить-публикацию"
    let победители = try await withThrowingTaskGroup(of: String?.self) { группа in
        for (имя, fd) in zip(имена, открытые) {
            группа.addTask {
                do {
                    try опубликоватьПапкуЖурнала(родитель: родитель, стадия: fd,
                                                временноеИмя: имя, итоговоеИмя: итог)
                    return имя
                } catch ОшибкаПубликацииПапкиЖурнала.цельУжеСуществует {
                    return nil
                }
            }
        }
        var принятые: [String] = []
        for try await имя in группа {
            if let имя { принятые.append(имя) }
        }
        return принятые
    }
    let победитель = try #require(победители.first)
    #expect(победители.count == 1)
    let опубликованное = корень.appendingPathComponent(итог)
    #expect(try String(contentsOf: опубликованное.appendingPathComponent("запрос.md"), encoding: .utf8) == победитель)
    #expect(try String(contentsOf: опубликованное.appendingPathComponent("отчёт.md"), encoding: .utf8) == "отчёт " + победитель)
    #expect(FileManager.default.fileExists(atPath: опубликованное.appendingPathComponent(
        "материалы/проверки-v2/отчёт-проверок.md").path))
    #expect(try FileManager.default.contentsOfDirectory(atPath: опубликованное.appendingPathComponent(
        "материалы/запуски-проверок").path).isEmpty)
    #expect(!FileManager.default.fileExists(atPath: корень.appendingPathComponent(победитель).path))
    let проигравший = try #require(имена.first { $0 != победитель })
    #expect(FileManager.default.fileExists(atPath: корень.appendingPathComponent(проигравший).path))
}

@Test func публикацияПапкиОтклоняетПодменуИПустуюЗанятуюЦель() throws {
    let (корень, родитель) = try создатьСтендПубликации()
    defer {
        _ = close(родитель)
        try? FileManager.default.removeItem(at: корень)
    }
    let имя = ".fum-журнал-исходник"
    let fd = try подготовитьПапку(имя, в: корень)
    defer { _ = close(fd) }
    let другоеИмя = ".fum-журнал-подмена"
    let другоеFD = try подготовитьПапку(другоеИмя, в: корень)
    defer { _ = close(другоеFD) }
    let итог = "занятая-папка"
    try FileManager.default.createDirectory(at: корень.appendingPathComponent(итог),
                                            withIntermediateDirectories: false)
    #expect(throws: ОшибкаПубликацииПапкиЖурнала.чужаяСтадия) {
        try опубликоватьПапкуЖурнала(родитель: родитель, стадия: fd,
                                    временноеИмя: другоеИмя, итоговоеИмя: "новая-папка")
    }
    #expect(throws: ОшибкаПубликацииПапкиЖурнала.цельУжеСуществует) {
        try опубликоватьПапкуЖурнала(родитель: родитель, стадия: fd,
                                    временноеИмя: имя, итоговоеИмя: итог)
    }
    #expect(throws: ОшибкаПубликацииПапкиЖурнала.неверноеИмя) {
        try опубликоватьПапкуЖурнала(родитель: родитель, стадия: fd,
                                    временноеИмя: имя, итоговоеИмя: "../чужая-папка")
    }
    #expect(!FileManager.default.fileExists(atPath: корень.appendingPathComponent("новая-папка").path))
    #expect(try FileManager.default.contentsOfDirectory(atPath: корень.appendingPathComponent(итог).path).isEmpty)
    #expect(FileManager.default.fileExists(atPath: корень.appendingPathComponent(имя).path))
}

private func создатьСтендПубликации() throws -> (URL, Int32) {
    let временный: URL
    if let путь = getenv("FUM_JOURNAL_TEST_TMPDIR") {
        let физическийПуть = String(cString: путь)
        try #require(физическийПуть.hasPrefix("/"))
        временный = URL(fileURLWithPath: физическийПуть, isDirectory: true)
    } else {
        временный = FileManager.default.temporaryDirectory
    }
    let корень = временный.appendingPathComponent("fum-pair-\(UUID())", isDirectory: true)
    try FileManager.default.createDirectory(at: корень, withIntermediateDirectories: false,
                                            attributes: [.posixPermissions: 0o700])
    return (корень, try #require(открытьКаталог(корень)))
}

private func открытьКаталог(_ путь: URL) -> Int32? {
    let fd = open(путь.path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC)
    return fd >= 0 ? fd : nil
}

private func подготовитьПапку(_ имя: String, в корне: URL) throws -> Int32 {
    let папка = корне.appendingPathComponent(имя)
    let машина = папка.appendingPathComponent("материалы/проверки-v2")
    try FileManager.default.createDirectory(at: машина.appendingPathComponent("материалы/запуски-проверок"),
                                            withIntermediateDirectories: true)
    try FileManager.default.createDirectory(at: папка.appendingPathComponent("материалы/запуски-проверок"),
                                            withIntermediateDirectories: false)
    try Data(имя.utf8).write(to: папка.appendingPathComponent("запрос.md"))
    try Data(("отчёт " + имя).utf8).write(to: папка.appendingPathComponent("отчёт.md"))
    try Data("машинный отчёт".utf8).write(to: машина.appendingPathComponent("отчёт-проверок.md"))
    return try #require(открытьКаталог(папка))
}
#endif
