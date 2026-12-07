import Foundation
import Testing
@testable import СтатистикаВызовов

@MainActor
@Suite
struct ТестыПрофиля {
    @Test
    func testРабочаяБольшаяСтрокаПринимаетсяБезСохраненияСодержимого() throws {
        let размер = 3_326_896
        let пустая = try строка("event_msg", ["public_fixture": ""])
        let большая = try строка("event_msg", ["public_fixture": String(repeating: "x", count: размер - пустая.count)])
        #expect(большая.count == размер)
        let отчёт = try сводка(метаданные() + большая + вызов())
        #expect(отчёт.прямыхВызовов == 1)
        #expect(try кодироватьСтатистику(отчёт).count < 10_000)
    }
    @Test
    func testНебезопасныйПрофильНеСоздаётФикстуру() async throws {
        let (база, корень, _) = try ТестыХранения().окружение()
        defer { try? FileManager.default.removeItem(at: база) }
        let ссылка = база.appendingPathComponent("ссылка")
        try FileManager.default.createSymbolicLink(at: ссылка, withDestinationURL: корень)
        do { _ = try await профильСтатистики(корень: ссылка, большой: false); Issue.record("символическая ссылка") } catch {}
        #expect(try FileManager.default.contentsOfDirectory(atPath: корень.path).isEmpty)
    }
    @Test
    func testМалыйПрофильФиксируетРеальныйПолныйПовтор() async throws {
        let (база, корень, _) = try ТестыХранения().окружение()
        defer { try? FileManager.default.removeItem(at: база) }
        let п = try await профильСтатистики(корень: корень, большой: false)
        #expect(п.вызовов == 32)
        #expect(п.инструментов == 32)
        #expect(п.событий == 64)
        #expect(п.повторПрочиталБайт == п.входБайт)
        #expect(п.пакетБайт > 0)
        #expect(п.пикРезидентнойПамятиПослеБайт > 0)
        #expect(п.замеры.map(\.этап) == ["импорт", "повтор-префикса", "отчёт-в-памяти", "кодирование-JSON", "replay-контейнера"])
        #expect(п.замеры.allSatisfy { $0.наносекунды > 0 })
        let до = try FileManager.default.contentsOfDirectory(atPath: корень.path).sorted()
        do { _ = try await профильСтатистики(корень: корень, большой: false); Issue.record("не перезаписывать") } catch {}
        #expect(try FileManager.default.contentsOfDirectory(atPath: корень.path).sorted() == до)
    }
}
