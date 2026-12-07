import Foundation
import Darwin
import Testing
@testable import СнимокАгентскойЗадачи
import КонтейнерНаблюдений

func временныйКорень() throws -> URL {
    let путь = FileManager.default.temporaryDirectory.appendingPathComponent("fum-снимок-" + UUID().uuidString)
    try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false)
    guard let физический = realpath(путь.path, nil) else { throw ОшибкаСнимка.неверныйВвод }
    defer { free(физический) }
    return URL(fileURLWithPath: String(cString: физический))
}

@MainActor @Suite
struct ХранениеTests {
    @Test
    func testНовыйЭкземплярВосстанавливаетНеподтверждённыйЭффект() async throws {
        let корень = try временныйКорень()
        defer { try? FileManager.default.removeItem(at: корень) }
        let первое = try ХранилищеСнимка(корень: корень, задача: задачаПримера, запись: true)
        let вход = запись(1, .команда(операция: "операция-1", фаза: .отправлена, эффект: "открыта-задача-1", корректирует: nil), канал: .команда)
        let до = try await первое.принять(вход)
        await первое.закрыть()
        let второе = try ХранилищеСнимка(корень: корень, задача: задачаПримера, запись: false)
        let после = try await второе.получить()
        await второе.закрыть()
        #expect(до == после)
        #expect(после.операции.count == 1)
        #expect(после.операции.first?.подтверждение == nil)
        let контейнер = try Сегмент(кореньДанных: корень, запись: false, создать: false)
        defer { контейнер.закрыть() }
        #expect(контейнер.записи.count == 1)
        #expect(!(try контейнер.извлечь("н-1").isEmpty))
    }

    @Test
    func testПовторПослеReopenНеСоздаётНовогоПерехода() async throws {
        let корень = try временныйКорень()
        defer { try? FileManager.default.removeItem(at: корень) }
        let первое = try ХранилищеСнимка(корень: корень, задача: задачаПримера, запись: true)
        let вход = запись(1, .значение(поле: .текущаяРабота, контекст: "", текст: "сборка"))
        let до = try await первое.принять(вход)
        await первое.закрыть()
        let второе = try ХранилищеСнимка(корень: корень, задача: задачаПримера, запись: true)
        let после = try await второе.принять(вход)
        await второе.закрыть()
        #expect(до == после)
        let контейнер = try Сегмент(кореньДанных: корень, запись: false, создать: false)
        defer { контейнер.закрыть() }
        #expect(контейнер.записи.count == 1)
    }
}
