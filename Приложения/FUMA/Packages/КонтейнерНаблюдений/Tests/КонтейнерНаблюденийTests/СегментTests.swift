import Foundation
import Darwin
import Testing
@testable import КонтейнерНаблюдений

struct СегментTests {
    @Test func ростПоИсточникам() throws {
        let путь = try корень()
        defer { try? FileManager.default.removeItem(at: путь) }
        let файл = путь.appendingPathComponent("сегмент.fumobs")
        let запись = try Сегмент(кореньДанных: путь, запись: true)
        var размеры = [Int]()
        var предыдущий = 0
        for (номер, источник) in ["а", "б", "а"].enumerated() {
            let описание = ОписаниеНаблюдения(идентификатор: "шаг-\(номер)", тип: "вход", источник: источник)
            let данные = Data(repeating: 1, count: номер + 1)
            _ = try запись.добавить(описание, данные: данные)
            _ = try запись.добавить(описание, данные: данные)
            let конец = try Data(contentsOf: файл).count
            размеры.append(конец - предыдущий)
            предыдущий = конец
        }
        let рост = запись.рост
        #expect(рост.map(\.байт) == размеры)
        #expect(рост.map(\.квитанция.описание.источник) == ["а", "б", "а"])
        запись.закрыть()
        var байты = try Data(contentsOf: файл)
        байты.append(0)
        try байты.write(to: файл)
        let чтение = try Сегмент(кореньДанных: путь, запись: false)
        #expect(чтение.естьХвост)
        #expect(чтение.рост == рост)
    }

    func корень() throws -> URL {
        let путь = FileManager.default.temporaryDirectory.appendingPathComponent("контейнер-тест-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false)
        guard let физический = realpath(путь.path, nil) else { throw ОшибкаКонтейнера.система(errno) }
        defer { free(физический) }
        return URL(fileURLWithPath: String(cString: физический))
    }

    @Test func произвольныеБайтыИНеизвестныйТип() throws {
        let путь = try корень(); defer { try? FileManager.default.removeItem(at: путь) }
        let данные = Data((0...255).map(UInt8.init)) + Data("\nFUMOBS01\n{}\u{0}".utf8)
        let описание = ОписаниеНаблюдения(идентификатор: "неизвестный-1", тип: "будущий/тип")
        let писатель = try Сегмент(кореньДанных: путь, запись: true)
        let квитанция = try писатель.добавить(описание, данные: данные)
        писатель.закрыть()
        let читатель = try Сегмент(кореньДанных: путь, запись: false)
        #expect(читатель.записи == [квитанция])
        #expect(try читатель.извлечь(описание.идентификатор) == данные)
    }

    @Test func короткаяЗаписьИДедупликация() throws {
        let путь = try корень(); defer { try? FileManager.default.removeItem(at: путь) }
        let операции = ФайловыеОперации(запись: { дескриптор, буфер in
            let число = Darwin.write(дескриптор, буфер.baseAddress, min(7, буфер.count))
            if число < 0 { throw ОшибкаКонтейнера.система(errno) }; return число
        }, синхронизация: { дескриптор in
            if fsync(дескриптор) != 0 { throw ОшибкаКонтейнера.система(errno) }
        })
        let писатель = try Сегмент(кореньДанных: путь, запись: true, операции: операции)
        let описание = ОписаниеНаблюдения(идентификатор: "повтор", тип: "байты")
        let данные = Data(repeating: 19, count: 3073)
        let первая = try писатель.добавить(описание, данные: данные)
        #expect(try писатель.добавить(описание, данные: данные) == первая)
        #expect(писатель.записи.count == 1)
        #expect(throws: ОшибкаКонтейнера.конфликтИдентификатора) {
            try писатель.добавить(описание, данные: Data([42]))
        }
        #expect(try писатель.извлечь("повтор") == данные)
    }

    @Test func отказСинхронизацииНеДаётПодтверждение() throws {
        let путь = try корень(); defer { try? FileManager.default.removeItem(at: путь) }
        let подготовка = try Сегмент(кореньДанных: путь, запись: true); подготовка.закрыть()
        let операции = ФайловыеОперации(запись: { дескриптор, буфер in
            let число = Darwin.write(дескриптор, буфер.baseAddress, буфер.count)
            if число < 0 { throw ОшибкаКонтейнера.система(errno) }; return число
        }, синхронизация: { _ in throw ОшибкаКонтейнера.система(EIO) })
        let писатель = try Сегмент(кореньДанных: путь, запись: true, операции: операции)
        #expect(throws: ОшибкаКонтейнера.система(EIO)) {
            try писатель.добавить(ОписаниеНаблюдения(идентификатор: "неясный", тип: "байты"), данные: Data([1]))
        }
    }

    @Test func заполненныйНосительНеДаётПодтверждение() throws {
        let путь = try корень(); defer { try? FileManager.default.removeItem(at: путь) }
        let подготовка = try Сегмент(кореньДанных: путь, запись: true); подготовка.закрыть()
        let операции = ФайловыеОперации(запись: { _, _ in throw ОшибкаКонтейнера.система(ENOSPC) },
                                      синхронизация: { _ in })
        let писатель = try Сегмент(кореньДанных: путь, запись: true, операции: операции)
        #expect(throws: ОшибкаКонтейнера.система(ENOSPC)) {
            try писатель.добавить(ОписаниеНаблюдения(идентификатор: "места-нет", тип: "байты"), данные: Data([1]))
        }
    }

    @Test func усечениеВторойГруппыНаКаждомБайте() throws {
        let путь = try корень(); defer { try? FileManager.default.removeItem(at: путь) }
        let писатель = try Сегмент(кореньДанных: путь, запись: true)
        _ = try писатель.добавить(ОписаниеНаблюдения(идентификатор: "первая", тип: "байты"), данные: Data([1, 2]))
        let файл = путь.appendingPathComponent("сегмент.fumobs")
        let первыйРазмер = try Data(contentsOf: файл).count
        _ = try писатель.добавить(ОписаниеНаблюдения(идентификатор: "вторая", тип: "байты"), данные: Data([3, 4]))
        писатель.закрыть()
        let полныеБайты = try Data(contentsOf: файл)
        for граница in (первыйРазмер + 1)..<полныеБайты.count {
            let обрезанные = полныеБайты.prefix(граница)
            try обрезанные.write(to: файл)
            let читатель = try Сегмент(кореньДанных: путь, запись: false)
            #expect(читатель.естьХвост)
            #expect(читатель.записи.count == 1)
            #expect(try читатель.извлечь("первая") == Data([1, 2]))
            читатель.закрыть()
            #expect(try Data(contentsOf: файл) == обрезанные)
        }
        let восстановитель = try Сегмент(кореньДанных: путь, запись: true)
        #expect(throws: ОшибкаКонтейнера.неполныйХвост) {
            try восстановитель.добавить(ОписаниеНаблюдения(идентификатор: "третья", тип: "байты"), данные: Data())
        }
        try восстановитель.восстановитьХвост()
        #expect(try Data(contentsOf: файл).count == первыйРазмер)
        _ = try восстановитель.добавить(ОписаниеНаблюдения(идентификатор: "третья", тип: "байты"), данные: Data([5]))
        #expect(восстановитель.записи.count == 2)
    }

    @Test func снимокОткрытогоПисателяСохраняетПоследнююПринятуюЗапись() throws {
        let исходный = try корень()
        defer { try? FileManager.default.removeItem(at: исходный) }
        let цель = try корень()
        defer { try? FileManager.default.removeItem(at: цель) }
        let писатель = try Сегмент(кореньДанных: исходный, запись: true)
        defer { писатель.закрыть() }

        let первая = try писатель.добавить(
            ОписаниеНаблюдения(идентификатор: "до-снимка", тип: "редакция"), данные: Data([1]))
        #expect(throws: ОшибкаКонтейнера.занят) {
            try Сегмент(кореньДанных: исходный, запись: false).закрыть()
        }
        let квитанция = try писатель.скопироватьПодтверждённое(в: цель)
        #expect(квитанция.записей == 1)

        _ = try писатель.добавить(
            ОписаниеНаблюдения(идентификатор: "после-снимка", тип: "редакция"), данные: Data([2]))
        let копия = try Сегмент(кореньДанных: цель, запись: false)
        defer { копия.закрыть() }
        #expect(копия.записи == [первая])
        #expect(try копия.извлечь(первая.описание.идентификатор) == Data([1]))
        #expect(писатель.записи.count == 2)
    }

    @Test func копияОборванногоСегментаПродолжаетЦелуюЦепочку() throws {
        let исходный = try корень()
        defer { try? FileManager.default.removeItem(at: исходный) }
        let цель = try корень()
        defer { try? FileManager.default.removeItem(at: цель) }
        let файл = исходный.appendingPathComponent("сегмент.fumobs")
        let файлКопии = цель.appendingPathComponent("сегмент.fumobs")

        let писатель = try Сегмент(кореньДанных: исходный, запись: true)
        let описание = ОписаниеНаблюдения(идентификатор: "принято", тип: "редакция")
        let первая = try писатель.добавить(описание, данные: Data([1, 2]))
        let префикс = try Data(contentsOf: файл)
        _ = try писатель.добавить(ОписаниеНаблюдения(идентификатор: "оборвано", тип: "редакция"), данные: Data([3]))
        писатель.закрыть()
        let сХвостом = try Data(contentsOf: файл).dropLast()
        try сХвостом.write(to: файл)

        let читатель = try Сегмент(кореньДанных: исходный, запись: false)
        let квитанция = try читатель.скопироватьПодтверждённое(в: цель)
        #expect(квитанция.записей == 1)
        #expect(квитанция.байтКопии == префикс.count)
        #expect(квитанция.байтХвоста == сХвостом.count - префикс.count)
        #expect(квитанция.последнийХэшЦепочки == строкаХэша(префикс.suffix(32)))
        #expect(try Data(contentsOf: файлКопии) == префикс)
        #expect(throws: ОшибкаКонтейнера.система(EEXIST)) { try читатель.скопироватьПодтверждённое(в: цель) }
        #expect(throws: ОшибкаКонтейнера.занят) { try читатель.скопироватьПодтверждённое(в: исходный) }

        let продолжение = try Сегмент(кореньДанных: цель, запись: true, создать: false)
        #expect(продолжение.записи == [первая])
        #expect(!продолжение.естьХвост)
        _ = try продолжение.добавить(ОписаниеНаблюдения(идентификатор: "продолжение", тип: "редакция"), данные: Data([4]))
        продолжение.закрыть()
        let проверка = try Сегмент(кореньДанных: цель, запись: false)
        #expect(проверка.записи.map(\.описание.идентификатор) == ["принято", "продолжение"])
        #expect(try Data(contentsOf: файл) == сХвостом)
    }

    @Test(arguments: [false, true])
    func ошибкаСинхронизацииКопииПриПубликации(_ послеПереименования: Bool) throws {
        let исходный = try корень()
        defer { try? FileManager.default.removeItem(at: исходный) }
        let цель = try корень()
        defer { try? FileManager.default.removeItem(at: цель) }
        let файл = исходный.appendingPathComponent("сегмент.fumobs")
        let писатель = try Сегмент(кореньДанных: исходный, запись: true)
        _ = try писатель.добавить(ОписаниеНаблюдения(идентификатор: "принято", тип: "байты"), данные: Data([1]))
        писатель.закрыть()
        let исходныеБайты = try Data(contentsOf: файл)
        let операции = ФайловыеОперации(запись: ФайловыеОперации.системные.запись, синхронизация: { fd in
            var сведения = stat()
            guard fstat(fd, &сведения) == 0 else { throw ОшибкаКонтейнера.система(errno) }
            let каталог = сведения.st_mode & S_IFMT == S_IFDIR
            if каталог == послеПереименования { throw ОшибкаКонтейнера.система(EIO) }
            try ФайловыеОперации.системные.синхронизация(fd)
        })
        let читатель = try Сегмент(кореньДанных: исходный, запись: false, операции: операции)
        let ошибка: ОшибкаКонтейнера = послеПереименования ? .копияНеПодтверждена : .система(EIO)
        #expect(throws: ошибка) { try читатель.скопироватьПодтверждённое(в: цель) }

        let имена = try FileManager.default.contentsOfDirectory(atPath: цель.path)
        if послеПереименования {
            #expect(имена == ["сегмент.fumobs"])
            #expect(try Data(contentsOf: цель.appendingPathComponent("сегмент.fumobs")) == исходныеБайты)
        } else {
            #expect(имена.isEmpty)
        }
        #expect(try Data(contentsOf: файл) == исходныеБайты)
    }

    @Test func повреждениеПолнойГруппыНеОбрезается() throws {
        let путь = try корень(); defer { try? FileManager.default.removeItem(at: путь) }
        let писатель = try Сегмент(кореньДанных: путь, запись: true)
        _ = try писатель.добавить(ОписаниеНаблюдения(идентификатор: "целостность", тип: "байты"), данные: Data([1, 2, 3]))
        писатель.закрыть()
        let файл = путь.appendingPathComponent("сегмент.fumobs")
        let исходные = try Data(contentsOf: файл)
        for смещение in исходные.indices {
            var испорченные = исходные; испорченные[смещение] ^= 1
            try испорченные.write(to: файл)
            #expect(throws: (any Error).self) { try Сегмент(кореньДанных: путь, запись: true) }
            #expect(try Data(contentsOf: файл) == испорченные)
        }
    }

    @Test func отдельныйПроцессВоспроизводитБайты() throws {
        let путь = try корень(); defer { try? FileManager.default.removeItem(at: путь) }
        let вход = путь.appendingPathComponent("вход.bin")
        let данные = Data((0...255).map(UInt8.init))
        try данные.write(to: вход)
        let каталог: URL
        if let путь = ProcessInfo.processInfo.environment["FUM_TEST_BIN_DIR"], !путь.isEmpty {
            каталог = URL(fileURLWithPath: путь, isDirectory: true)
        } else {
            каталог = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
                .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(".build/debug")
        }
        func запустить(_ имя: String, _ аргументы: [String]) throws -> Data {
            let процесс = Process(); let канал = Pipe()
            процесс.executableURL = каталог.appendingPathComponent(имя)
            процесс.arguments = аргументы; процесс.standardOutput = канал
            try процесс.run()
            let ответ = канал.fileHandleForReading.readDataToEndOfFile()
            процесс.waitUntilExit(); #expect(процесс.terminationStatus == 0)
            return ответ
        }
        let ответ = try запустить("писатель-контейнера", ["добавить", путь.path, "процесс", "будущий/тип", вход.path])
        #expect(!ответ.isEmpty)
        let извлечённые = try запустить("читатель-контейнера", ["извлечь", путь.path, "процесс"])
        #expect(извлечённые == данные)
    }
}
