import Foundation
import Testing
@testable import СтатистикаВызовов

@Suite
struct ТестыКоманды {
    func выполнить(_ аргументы: [String]) throws -> (Int32, Data, Data) {
        let процесс = Process()
        let каталог: URL
        if let путь = ProcessInfo.processInfo.environment["FUM_TEST_BIN_DIR"], !путь.isEmpty {
            каталог = URL(fileURLWithPath: путь, isDirectory: true)
        } else {
            каталог = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
                .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(".build/debug")
        }
        процесс.executableURL = каталог.appendingPathComponent("статистика-вызовов")
        процесс.arguments = аргументы
        let вывод = Pipe(); let ошибки = Pipe()
        процесс.standardOutput = вывод; процесс.standardError = ошибки
        try процесс.run()
        let данные = вывод.fileHandleForReading.readDataToEndOfFile()
        let диагностика = ошибки.fileHandleForReading.readDataToEndOfFile()
        процесс.waitUntilExit()
        return (процесс.terminationStatus, данные, диагностика)
    }
    @Test
    func test_ТриПроцессаИРазметкаИзТогоЖеОтчёта() throws {
        let временный = try временныйКаталог()
        defer { try? FileManager.default.removeItem(at: временный) }
        guard let физический = realpath(временный.path, nil) else { throw ОшибкаСтатистики.формат }
        defer { free(физический) }
        let база = URL(fileURLWithPath: String(cString: физический))
        let вход = база.appendingPathComponent("публичный.jsonl")
        let корень = база.appendingPathComponent("данные")
        try FileManager.default.createDirectory(at: корень, withIntermediateDirectories: false)
        try (метаданные() + вызов() + результат() + результат(NSNull())).write(to: вход)
        let общие = ["--выход", корень.path, "--задача", задачаФикстуры]
        let первый = try выполнить(["импорт", "--вход", вход.path] + общие)
        #expect(первый.0 == 0)
        let отчёт = try JSONDecoder().decode(ОтчётСтатистики.self, from: первый.1)
        #expect(отчёт.прямыхВызовов == 1)
        #expect(отчёт.несопряжённыхРезультатов == 1)
        let повтор = try выполнить(["импорт", "--вход", вход.path] + общие)
        #expect(повтор.1 == первый.1)
        try FileManager.default.removeItem(at: вход)
        let восстановленный = try выполнить(["отчёт"] + общие)
        #expect(восстановленный.1 == первый.1)
        let разметка = try выполнить(["отчёт", "--формат", "markdown"] + общие)
        #expect(разметка.0 == 0)
        let текст = String(decoding: разметка.1, as: UTF8.self)
        #expect(текст.contains("functions.exec"))
        #expect(текст.contains("не доказывает"))
        #expect(!(текст.contains("ПРИВАТНЫЙ_ВЫВОД")))
    }
    @Test
    func test_КомандаБезЯвногоВходаИОшибкиНеВыдаютАргументы() throws {
        for аргументы in [[], ["импорт"], ["неизвестно", "НЕ_ПЕЧАТАТЬ_АРГУМЕНТ"], ["отчёт", "--выход", "/НЕ_ПЕЧАТАТЬ_АРГУМЕНТ"]] {
            let ответ = try выполнить(аргументы)
            #expect(ответ.0 == 2)
            #expect(ответ.1.isEmpty)
            #expect(!(String(decoding: ответ.2, as: UTF8.self).contains("НЕ_ПЕЧАТАТЬ_АРГУМЕНТ")))
        }
    }
}
