import Foundation
import Testing
import КонтейнерНаблюдений
@testable import СтатистикаВызовов

@MainActor
@Suite
struct ТестыХранения {
    func окружение() throws -> (URL, URL, URL) {
        let временный = try временныйКаталог()
        guard let физический = realpath(временный.path, nil) else { throw ОшибкаКонтейнера.система(errno) }
        defer { free(физический) }
        let база = URL(fileURLWithPath: String(cString: физический))
        let корень = база.appendingPathComponent("данные")
        try FileManager.default.createDirectory(at: корень, withIntermediateDirectories: false)
        return (база, корень, база.appendingPathComponent("источник.jsonl"))
    }
    @Test
    func testПараМеждуГруппамиИПовторПослеЗакрытия() async throws {
        let (база, корень, вход) = try окружение()
        defer { try? FileManager.default.removeItem(at: база) }
        let префикс = try метаданные() + вызов()
        try префикс.write(to: вход)
        let первый = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true)
        let а = try await первый.импортировать(вход)
        #expect(а.отчёт.прямыхВызовов == 1)
        await первый.закрыть()
        try (префикс + результат()).write(to: вход)
        let второй = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true)
        let б = try await второй.импортировать(вход)
        #expect(б.отчёт.сопряжённыхРезультатов == 1)
        #expect(б.отчёт.вызовы[0].задержкаНаносекунды == 250_000_000)
        let файл = корень.appendingPathComponent("сегмент.fumobs")
        let байты = try Data(contentsOf: файл)
        let повтор = try await второй.импортировать(вход)
        #expect(повтор.новыхСобытий == 0)
        #expect(повтор.отчёт == б.отчёт)
        #expect(try Data(contentsOf: файл) == байты)
        await второй.закрыть()
        try FileManager.default.removeItem(at: вход)
        let читатель = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: false)
        let восстановленный = try await читатель.получить()
        #expect(восстановленный == б.отчёт)
        await читатель.закрыть()
    }
    @Test
    func test_ПустаяГруппаИНедописанныйХвостПродвигаютТолькоЗавершённыеСтроки() async throws {
        let (база, корень, вход) = try окружение()
        defer { try? FileManager.default.removeItem(at: база) }
        let завершено = try метаданные() + строка("event_msg", ["text": "публичная фикстура"])
        let хвост = try вызов()
        try (завершено + хвост.dropLast()).write(to: вход)
        let х = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true)
        let а = try await х.импортировать(вход)
        #expect(а.отчёт.граница?.байт == завершено.count)
        #expect(а.новыхСобытий == 0)
        #expect(а.хвостБайт == хвост.count - 1)
        try (завершено + хвост).write(to: вход)
        let б = try await х.импортировать(вход)
        #expect(б.новыхСобытий == 1)
        await х.закрыть()
    }
    @Test
    func test_НевернаяИдентичностьИФорматНеСоздаютСегмент() async throws {
        let (база, корень, вход) = try окружение()
        defer { try? FileManager.default.removeItem(at: база) }
        let х = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true)
        for данные in [try метаданные("22222222-2222-4222-8222-222222222222"), try метаданные() + Data("{bad}\n".utf8)] {
            try данные.write(to: вход)
            do { _ = try await х.импортировать(вход); Issue.record("ожидался отказ") } catch {}
            #expect(!(FileManager.default.fileExists(atPath: корень.appendingPathComponent("сегмент.fumobs").path)))
        }
        await х.закрыть()
    }
    @Test
    func testКонфликтВКонцеНовойГруппыНеМеняетБайтыИУчёт() async throws {
        let (база, корень, вход) = try окружение()
        defer { try? FileManager.default.removeItem(at: база) }
        let начало = try метаданные() + вызов()
        try начало.write(to: вход)
        let х = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true)
        let до = try await х.импортировать(вход).отчёт
        let файл = корень.appendingPathComponent("сегмент.fumobs")
        let байты = try Data(contentsOf: файл)
        try (начало + вызов("call_b") + вызов(аргументы: "изменены")).write(to: вход)
        do { _ = try await х.импортировать(вход); Issue.record("ожидался конфликт") } catch {}
        let после = try await х.получить()
        #expect(после == до)
        #expect(try Data(contentsOf: файл) == байты)
        await х.закрыть()
    }
    @Test
    func test_ОтказСинхронизацииНеДаётПодтвержденияИПовторСноваСинхронизирует() async throws {
        for каталог in [false, true] {
            let (база, корень, вход) = try окружение()
            defer { try? FileManager.default.removeItem(at: база) }
            let пустой = try Сегмент(кореньДанных: корень, запись: true)
            пустой.закрыть()
            try (метаданные() + вызов() + результат()).write(to: вход)
            let операции = ФайловыеОперации(запись: ФайловыеОперации.системные.запись, синхронизация: { дескриптор in
                var сведения = stat()
                guard fstat(дескриптор, &сведения) == 0 else { throw ОшибкаКонтейнера.система(EIO) }
                if (сведения.st_mode & S_IFMT == S_IFDIR) == каталог { throw ОшибкаКонтейнера.система(EIO) }
                try ФайловыеОперации.системные.синхронизация(дескриптор)
            })
            let х = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true, операции: операции)
            do { _ = try await х.импортировать(вход); Issue.record("ожидался EIO") }
            catch { #expect((error as? ОшибкаКонтейнера) == .система(EIO)) }
            do { _ = try await х.получить(); Issue.record("неопределённый экземпляр") } catch {}
            await х.закрыть()
            let файл = корень.appendingPathComponent("сегмент.fumobs")
            let байты = try Data(contentsOf: файл)
            let повтор = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true, операции: операции)
            let видимый = try await повтор.получить()
            #expect(видимый.сопряжённыхРезультатов == 1)
            do { _ = try await повтор.импортировать(вход); Issue.record("повтор обязан fsync") }
            catch { #expect((error as? ОшибкаКонтейнера) == .система(EIO)) }
            await повтор.закрыть()
            let успех = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true)
            let итог = try await успех.импортировать(вход)
            #expect(итог.отчёт == видимый)
            #expect(try Data(contentsOf: файл) == байты)
            await успех.закрыть()
        }
    }
    @Test
    func test_ВыходВРепозиторийОтклоняетсяДоСозданияСегмента() throws {
        let (база, корень, _) = try окружение()
        defer { try? FileManager.default.removeItem(at: база) }
        try Data("gitdir: публичная фикстура".utf8).write(to: база.appendingPathComponent(".git"))
        #expect(throws: (any Error).self) { try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true) }
        #expect(!(FileManager.default.fileExists(atPath: корень.appendingPathComponent("сегмент.fumobs").path)))
    }
    @Test
    func test_РежимЧтенияНеОтравляетЧтениеИПисательЗанят() async throws {
        let (база, корень, вход) = try окружение()
        defer { try? FileManager.default.removeItem(at: база) }
        try (метаданные() + вызов()).write(to: вход)
        let х = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true)
        let до = try await х.импортировать(вход).отчёт
        #expect(throws: (any Error).self) { try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: true) }
        await х.закрыть()
        let ч = try ХранилищеСтатистики(корень: корень, задача: задачаФикстуры, запись: false)
        do { _ = try await ч.импортировать(вход); Issue.record("read-only") }
        catch { #expect((error as? ОшибкаКонтейнера) == .толькоЧтение) }
        let после = try await ч.получить()
        #expect(после == до)
        await ч.закрыть()
    }
}
