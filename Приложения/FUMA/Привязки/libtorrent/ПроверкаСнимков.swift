import AppKit
import QuartzCore
import os
import Foundation
import zlib
import CryptoKit
import Metal
import Virtualization

// Запускает образ приложения без окна на отдельном диске стенда.
@main @MainActor
struct ПроверкаСнимков {
    enum Сбой: Error {
        case загрузка, снимок, повтор, контраст
        case проверкаСнимка(строка: Int)
        case заголовок(строка: Int, сектор: Int, версия: UInt32, доступно: Int)
    }
    static var текущийШаг: Int?
    static func main() async {
        do { try проверитьДиагностику(); try проверитьВыборЛиста(); try await проверить() }
        catch {
            if let текущийШаг { print("Сбой стенда на шаге", текущийШаг) }
            print(error)
            exit(1)
        }
    }
    enum ОтказДиска: String, CaseIterable { case запись, сбросСПарой, сбросБезПары, ошибкаОтветаСброса, зависание }
    static func проверитьОтказЗаписи(_ каталог: URL, _ ресурсы: URL, _ опыт: ОтказДиска) async throws {
        let диск = каталог.appendingPathComponent(опыт.rawValue + ".fumdisk")
        let сохранено = опыт == .сбросСПарой || опыт == .ошибкаОтветаСброса
        try ДискРедактора.создатьЕдиный(диск, основа: Data(contentsOf: ресурсы.appendingPathComponent("Resources/seed.raw")))
        let маски = OSAllocatedUnfairLock(initialState: [Data]())
        func сеанс(_ отказ: Bool, контроль: Bool = false) async throws {
            let (носитель, вход) = try ДискРедактора.подключитьОкно(диск)
            var очередь = вход
            defer { очередь = ОчередьВвода() }
            let настройки = конфигурация(ресурсы, носитель)
            let имя = каталог.appendingPathComponent(опыт.rawValue + (отказ ? "-отказ" : контроль ? "-контроль" : "-возврат")).path
            var кадры = 0
            let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                               имя + ".mp4", имя + ".raw"]) { _, _, текст, сектор, заголовок, лист, _ in
                кадры += 1
                guard очередь.подтвердитьГостя(сектор, заголовок: заголовок) else { return nil }
                if кадры == 1 {
                    if контроль || (сохранено && !отказ) {
                        guard сектор == 4, лист.текст == "X", очередь.пуста,
                              маски.withLock({ $0 == (сохранено ? [текст] : [текст, текст]) }) else { return nil }
                        return Data(count: 512)
                    }
                    guard сектор == 2, лист.текст.isEmpty, очередь.пуста == отказ else { return nil }
                    if отказ {
                        var x = Data(count: 16)
                        x[0] = 2
                        x[8] = 88
                        guard очередь.добавить(x) else { return nil }
                    }
                    guard var пакет = очередь.передатьСтраницу(группировать: false) else { return nil }
                    пакет[505] = 7
                    if отказ {
                        switch опыт {
                        case .запись: пакет[506] = 0xe1
                        case .сбросСПарой, .сбросБезПары: пакет[506] = 0xe2
                        case .ошибкаОтветаСброса: пакет[506] = 0xe4
                        case .зависание: пакет[506] = 0xe6
                        }
                    }
                    return пакет
                }
                if отказ { return Data(count: 512) }
                guard !отказ, кадры == 2, сектор == 4, лист.текст == "X", очередь.пуста,
                      маски.withLock({ $0 == (сохранено ? [текст] : [текст, текст]) }) else { return nil }
                return Data(count: 512)
            }
            устройство.черновик = { маска in маски.withLock { $0.append(маска) } }
            defer { withExtendedLifetime((устройство, носитель)) {} }
            настройки.customVirtioDevices = [устройство.подключить()]
            if отказ && опыт == .зависание {
                try настройки.validate()
                let гость = VZVirtualMachine(configuration: настройки)
                try await гость.start()
                let срок = ContinuousClock.now.advanced(by: .seconds(10))
                while маски.withLock({ $0.isEmpty }), ContinuousClock.now < срок {
                    try await Task.sleep(for: .milliseconds(10))
                }
                var вопросы = 0
                let отмена = await ЗавершениеГостя.разрешить(гость, срок: .milliseconds(100),
                    сохранено: { очередь.пуста }, спросить: { вопросы += 1; return false })
                guard !отмена, вопросы == 1, гость.state == .running, !очередь.пуста else { throw Сбой.повтор }
                let выход = await ЗавершениеГостя.разрешить(гость, срок: .milliseconds(100),
                    сохранено: { очередь.пуста }, спросить: { вопросы += 1; return true })
                guard выход, вопросы == 2, гость.state == .stopped else { throw Сбой.повтор }
            } else {
                try await дождатьсяОстановки(настройки)
            }
            guard кадры == (отказ || контроль || сохранено ? 1 : 2), очередь.пуста != отказ,
                  маски.withLock({ $0.count }) == (отказ || сохранено ? 1 : 2) else { throw Сбой.повтор }
        }
        try await сеанс(true)
        func пара(стереть: Bool = false) async throws -> Data {
            // После остановки ВМ Virtualization может ещё удерживать дескриптор.
            let срок = ContinuousClock.now.advanced(by: .seconds(2))
            while true {
                let fd = open(диск.path, O_RDWR | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
                if fd < 0 {
                    guard errno == EWOULDBLOCK, ContinuousClock.now < срок else {
                        throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
                    }
                    try await Task.sleep(for: .milliseconds(10))
                    continue
                }
                let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
                defer { try? файл.close() }
                if стереть {
                    try файл.seek(toOffset: 1024)
                    try файл.write(contentsOf: Data(count: 1024))
                    try файл.synchronize()
                }
                try файл.seek(toOffset: 1024)
                guard let данные = try файл.read(upToCount: 1024), данные.count == 1024 else { throw Сбой.снимок }
                return данные
            }
        }
        let до = try await пара()
        guard до.allSatisfy({ $0 == 0 }) == (опыт == .запись || опыт == .зависание) else { throw Сбой.снимок }
        if опыт == .сбросБезПары {
            guard try await пара(стереть: true) == Data(count: 1024) else { throw Сбой.снимок }
        }
        try await сеанс(false)
        let после = try await пара()
        guard !после.allSatisfy({ $0 == 0 }), опыт == .запись || опыт == .зависание || после == до else { throw Сбой.снимок }
        try await сеанс(false, контроль: true)
        guard try await пара() == после else { throw Сбой.снимок }
        print("VirtIO — черновик восстановлен один раз", опыт.rawValue)
    }
    static func проверитьОтменуКадра() async throws {
        let очередь = ОчередьЧерновика()
        var показано = [Int]()
        очередь.передать { _ in показано.append(1) }
        очередь.подтвердить()
        очередь.передать { _ in показано.append(2) }
        await withCheckedContinuation { конец in
            очередь.передать { актуален in
                if актуален() { показано.append(3) }
                очередь.подтвердить()
                if актуален() { показано.append(4) }
                конец.resume()
            }
        }
        guard показано == [3] else { throw Сбой.повтор }
        print("Metal — отмена до обработки, замена и отмена при подготовке кадра")
    }
    static func проверитьДиагностику() throws {
        for размер in [512, 511] {
            do {
                try проверитьЗаголовок(Data(count: размер), 0, 2, сектор: 19)
                throw Сбой.повтор
            } catch Сбой.заголовок(let строка, 19, 2, let доступно) {
                guard строка > 0, доступно == размер else { throw Сбой.повтор }
            }
        }
    }

    static func проверитьВыборЛиста() throws {
        typealias Лист = ПробаVirtIO.ЛистГостя
        var выбор = ВводХолста()
        let старт = DispatchTime.now()
        let старый = Лист(граница: 4, номер: 0, текст: "А")
        let новый = Лист(граница: 6, номер: 0, текст: "А\n")
        let пустой = Лист(граница: 8, номер: 1, текст: "")
        let следующий = Лист(граница: 10, номер: 1, текст: "ё")
        func кадр(_ лист: Лист, _ мс: Int, _ свободно: Bool = true) -> UInt64? {
            выбор.принять(лист, свободно: свободно, сейчас: старт + .milliseconds(мс))?.граница
        }
        guard кадр(старый, 0) == nil, кадр(старый, 900) == nil,
              кадр(новый, 1000) == nil, кадр(новый, 1749) == nil,
              кадр(новый, 1750) == 6, кадр(новый, 3000) == nil,
              кадр(пустой, 3100) == nil, кадр(пустой, 4000) == nil,
              кадр(следующий, 4100) == nil, кадр(следующий, 4900, false) == nil,
              кадр(.init(граница: 12, номер: 1, текст: "ё!"), 5000) == nil,
              кадр(.init(граница: 12, номер: 1, текст: "ё!"), 5750) == 12,
              кадр(старый, 6000) == nil, кадр(старый, 7000) == nil
        else { throw Сбой.повтор }
        print("Выбор листа FUMA без повтора при восстановлении и смене кадра")
    }

    static func проверитьОбрывГруппы(_ диск: URL, основа: Data, адрес: UInt64, блок: Data,
                                       события: [Data], принято: Int?, одиночная: Bool = false) throws {
        let каталог = диск.deletingLastPathComponent().appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
        let местный = каталог.appendingPathComponent("FUMOS")
        try FileManager.default.createDirectory(at: местный, withIntermediateDirectories: false)
        let проба = местный.appendingPathComponent("live.fumdisk")
        try ДискРедактора.создатьЕдиный(проба, основа: основа)
        // Оставляем место ровно до конца страницы группы.
        let раздел = Int(адрес * 512) + 4096
        let образ = try Data(contentsOf: проба, options: .alwaysMapped)
        guard раздел < ДискРедактора.разделВвода else { throw Сбой.снимок }
        var тесный = Data(образ.prefix(раздел))
        тесный.append(образ.dropFirst(Int(ДискРедактора.разделВвода)))
        try тесный.write(to: проба, options: .atomic)
        var журнал = try ОчередьВвода(диск: проба, единый: true)
        guard журнал.подтвердить(адрес, принято: адрес), журнал.добавитьГруппу(события) else { throw Сбой.повтор }
        if одиночная {
            guard журнал.передать() == события.first else { throw Сбой.повтор }
        } else {
            guard журнал.выдатьГруппу(готово: 4) == события else { throw Сбой.повтор }
        }
        журнал = ОчередьВвода()
        let файл = try FileHandle(forUpdating: проба)
        try файл.seek(toOffset: адрес * 512)
        try файл.write(contentsOf: блок)
        try файл.synchronize()
        try файл.close()
        let цель = каталог.appendingPathComponent("перенос")
        let рабочий: URL
        if принято == nil {
            do {
                _ = try ОчередьВвода.дискОкна(каталог, ресурсы: каталог, хранилище: цель)
                print("Ошибка переноса повреждённой группы")
                throw Сбой.снимок
            } catch CocoaError.fileReadCorruptFile {}
            guard !FileManager.default.fileExists(atPath: цель.path) else { throw Сбой.снимок }
            рабочий = проба
        } else {
            рабочий = try ОчередьВвода.дискОкна(каталог, ресурсы: каталог, хранилище: цель)
            guard рабочий == цель.appendingPathComponent("live.fumdisk"),
                  FileManager.default.contentsEqual(atPath: проба.path, andPath: рабочий.path)
            else { throw Сбой.снимок }
        }
        let доРоста = try Data(contentsOf: рабочий)
        if принято == nil {
            do {
                _ = try ДискРедактора(рабочий, единый: true)
                print("Ошибка роста с повреждённой выдачей")
                throw Сбой.снимок
            } catch CocoaError.fileReadCorruptFile {}
            guard try Data(contentsOf: рабочий) == доРоста else { throw Сбой.снимок }
        } else {
            (_, журнал) = try ДискРедактора.подключитьОкно(рабочий)
            let послеРоста = try Data(contentsOf: рабочий, options: .alwaysMapped)
            guard послеРоста.count > доРоста.count,
                  послеРоста.prefix(раздел) == доРоста.prefix(раздел),
                  послеРоста.suffix(доРоста.count - раздел) == доРоста.dropFirst(раздел)
            else { throw Сбой.снимок }
        }
        guard let принято else {
            do {
                _ = try ОчередьВвода(диск: рабочий, создать: false, единый: true)
                print("Ошибка открытия очереди с повреждённой выдачей")
                throw Сбой.снимок
            } catch CocoaError.fileReadCorruptFile {}
            guard try Data(contentsOf: рабочий) == доРоста else { throw Сбой.снимок }
            return
        }
        let конец = адрес + UInt64(2 * принято)
        if одиночная {
            guard журнал.подтвердить(конец, принято: конец) else { throw Сбой.повтор }
        } else {
            guard !журнал.сверитьГруппу(сектор: конец + 2, принято: конец),
                  журнал.сверитьГруппу(сектор: конец, принято: конец)
            else { throw Сбой.повтор }
        }
        журнал = ОчередьВвода()
        журнал = try ОчередьВвода(диск: рабочий, создать: false, единый: true)
        guard журнал.подтвердить(конец, принято: конец) else { throw Сбой.повтор }
        for i in принято..<4 {
            let следующий = адрес + UInt64(2 * (i + 1))
            guard журнал.передать() == события[i], журнал.подтвердить(следующий, принято: следующий)
            else { throw Сбой.повтор }
        }
        guard журнал.пуста else { throw Сбой.повтор }
    }

    static func проверитьЗаголовок(_ данные: Data, _ начало: Int, _ версия: UInt32, сектор: Int? = nil,
                                        строка: Int = #line) throws {
        let номер = сектор ?? начало / 512
        let доступно = начало >= данные.startIndex && начало <= данные.endIndex ? данные.endIndex - начало : 0
        guard доступно >= 512 else {
            throw Сбой.заголовок(строка: строка, сектор: номер, версия: версия, доступно: доступно)
        }
        let сдвиг = начало - данные.startIndex
        func слово(_ смещение: Int) -> UInt32 {
            данные.withUnsafeBytes {
                UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: сдвиг + смещение, as: UInt32.self))
            }
        }
        var сумма = UInt32.max
        for i in 0..<512 {
            if !(20..<24).contains(i) { сумма ^= UInt32(данные[начало + i]) }
            for _ in 0..<8 {
                сумма = (сумма >> 1) ^ (сумма & 1 == 0 ? 0 : 0xedb88320)
            }
        }
        guard слово(4) == версия, слово(12) == номер, слово(20) == ~сумма else {
            throw Сбой.заголовок(строка: строка, сектор: номер, версия: версия, доступно: доступно)
        }
    }

    static func проверитьMetal(_ маска: Data, масштаб: Int, ответ: Data? = nil, проба: Bool = false) async throws {
        guard let gpu = MTLCreateSystemDefaultDevice(), let очередь = gpu.makeCommandQueue(),
              let команда = очередь.makeCommandBuffer(),
              let видео = gpu.makeBuffer(length: 640 * 480 * 4),
              let текст = маска.withUnsafeBytes({ gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count) })
        else { throw Сбой.контраст }
        let описание = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm,
            width: 80 * масштаб, height: 57 * масштаб, mipmapped: false)
        описание.storageMode = .shared
        описание.usage = .shaderWrite
        let конвейер = try await КомпозицияMetal.создать(gpu)
        guard let холст = gpu.makeTexture(descriptor: описание),
              let код = команда.makeComputeCommandEncoder() else { throw Сбой.контраст }
        if let ответ { ответ.copyBytes(to: видео.contents().assumingMemoryBound(to: UInt8.self), count: ответ.count) }
        var основа: MTLBuffer?
        if проба {
            var старое = Data(count: 384000)
            старое[0] = 255
            старое[2] = 255
            основа = старое.withUnsafeBytes { gpu.makeBuffer(bytes: $0.baseAddress!, length: $0.count) }
        }
        КомпозицияMetal.наложить(код, конвейер, видео, текст, холст, ответ: ответ != nil, сохранено: основа)
        let готово = await withCheckedContinuation { продолжение in
            команда.addCompletedHandler { результат in
                продолжение.resume(returning: результат.status == .completed)
            }
            команда.commit()
        }
        guard готово else { throw Сбой.контраст }
        if проба {
            // Три соседних пикселя — сохранённый, новый и удалённый штрихи.
            var п = [UInt8](repeating: 0, count: 12)
            холст.getBytes(&п, bytesPerRow: 12, from: MTLRegionMake2D(0, 900, 3, 1), mipmapLevel: 0)
            guard п[2] < 30, (120...150).contains(п[4]), п[4] == п[5], п[5] == п[6],
                  п[8] > 245 else { throw Сбой.контраст }
            print("Metal — сохранённый, новый, удалённый BGRA", п)
            return
        }
        if let ответ {
            guard let i = ответ.firstIndex(where: { $0 > 200 }) else { throw Сбой.контраст }
            var пиксель: UInt32 = 0
            холст.getBytes(&пиксель, bytesPerRow: 4, from: MTLRegionMake2D(i % 1600, 70 + i / 1600, 1, 1), mipmapLevel: 0)
            guard пиксель & 255 < 110 else { throw Сбой.контраст }
            return
        }
        if масштаб != 20 {
            let высота = 12 * масштаб
            var ячейка = [UInt8](repeating: 0, count: масштаб * высота * 4)
            холст.getBytes(&ячейка, bytesPerRow: масштаб * 4,
                from: MTLRegionMake2D(9 * масштаб, 45 * масштаб, масштаб, высота), mipmapLevel: 0)
            let красный = stride(from: 2, to: ячейка.count, by: 4).map { ячейка[$0] }
            guard красный.contains(where: { $0 < 100 }), красный.contains(250),
                  stride(from: 3, to: ячейка.count, by: 4).allSatisfy({ ячейка[$0] == 255 })
            else { throw Сбой.контраст }
            print("Metal", холст.width, холст.height, "контраст A")
            return
        }
        var пиксели = [UInt8](repeating: 0, count: 20 * 240 * 4)
        холст.getBytes(&пиксели, bytesPerRow: 80, from: MTLRegionMake2D(180, 900, 20, 240), mipmapLevel: 0)
        var тёмные = 0
        for i in 0..<(20 * 240) {
            let покрытие = Int(маска[i / 20 * 1600 + 180 + i % 20])
            for (канал, цвет) in [53, 38, 24].enumerated() {
                let образец = 250 - ((250 - цвет) * покрытие + 127) / 255
                guard abs(Int(пиксели[i * 4 + канал]) - образец) <= 1 else { throw Сбой.контраст }
            }
            guard пиксели[i * 4 + 3] == 255 else { throw Сбой.контраст }
            if пиксели[i * 4 + 2] <= 25 { тёмные += 1 }
        }
        guard тёмные > 0 else { throw Сбой.контраст }
        print("Metal", gpu.name, "тёмных пикселей A", тёмные)
    }

    // Синтетическая история. Только последняя пара содержит итоговый текст.
    static func длинныйЖурнал(_ исходный: URL, _ цель: URL, _ последняяПара: Int) throws {
        let источник = try Data(contentsOf: исходный, options: .alwaysMapped)
        var журнал = Data(источник.prefix(1024))
        for номер in 2..<16386 {
            let начало = номер >= 16384 ? последняяПара : 1024
            var сектор = Data(источник[начало..<(начало + 512)])
            сектор[4] = номер.isMultiple(of: 2) ? 2 : 1
            withUnsafeBytes(of: UInt32(номер).littleEndian) { сектор.replaceSubrange(12..<16, with: $0) }
            сектор.resetBytes(in: 20..<24)
            let сумма = сектор.withUnsafeBytes { UInt32(crc32(0, $0.bindMemory(to: UInt8.self).baseAddress, 512)) }
            withUnsafeBytes(of: сумма.littleEndian) { сектор.replaceSubrange(20..<24, with: $0) }
            журнал.append(сектор)
        }
        try журнал.write(to: цель, options: .withoutOverwriting)
        let файл = try FileHandle(forUpdating: цель)
        try файл.truncate(atOffset: UInt64(источник.count))
        try файл.synchronize()
        try файл.close()
    }

    static func конфигурация(_ ресурсы: URL, _ файл: ДискРедактора) -> VZVirtualMachineConfiguration {
        let настройки = VZVirtualMachineConfiguration()
        настройки.bootLoader = VZLinuxBootLoader(kernelURL: ресурсы.appendingPathComponent("Resources/FUMOS.Image"))
        настройки.cpuCount = 1
        настройки.memorySize = 256 * 1024 * 1024
        настройки.storageDevices = [файл.устройство]
        let экран = VZVirtioGraphicsDeviceConfiguration()
        экран.scanouts = [VZVirtioGraphicsScanoutConfiguration(widthInPixels: 640, heightInPixels: 480)]
        настройки.graphicsDevices = [экран]
        return настройки
    }

    static func дождатьсяОстановки(_ настройки: VZVirtualMachineConfiguration) async throws {
        try настройки.validate()
        let гость = VZVirtualMachine(configuration: настройки)
        try await гость.start()
        let срок = ContinuousClock.now.advanced(by: .seconds(10))
        while гость.state == .running && ContinuousClock.now < срок {
            try await Task.sleep(for: .milliseconds(10))
        }
        if гость.canStop { try await гость.stop(); throw Сбой.загрузка }
        guard гость.state == .stopped else { throw Сбой.повтор }
    }

    static func проверитьОтказОкна(_ каталог: URL, _ ресурсы: URL) async throws {
        let стенд = каталог.appendingPathComponent("отказ-окна")
        let сеанс = стенд.appendingPathComponent("FUMOS")
        let старый = стенд.appendingPathComponent("live.raw")
        try FileManager.default.createDirectory(at: стенд, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: стенд) }
        let основа = try Data(contentsOf: каталог.appendingPathComponent("live.raw"))
        var битый = основа
        битый[0] ^= 1
        try битый.write(to: старый)
        do {
            _ = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы)
            throw Сбой.повтор
        } catch CocoaError.fileReadCorruptFile {}
        guard !FileManager.default.fileExists(atPath: сеанс.path),
              try Data(contentsOf: старый) == битый else { throw Сбой.снимок }
        var страница = основа
        страница.replaceSubrange(0..<8, with: "FUMAINP2".utf8)
        страница[8] = 1
        страница[16] = 2
        страница[24] = 65
        страница[1024..<1536] = основа[512..<1024]
        страница[1048] = 1
        страница[1049] = 65
        страница[1492] = 2
        let перенос = стенд.appendingPathComponent("перенос")
        for позиция in [8, 1048, 1049, 1492, 4095] {
            var обрыв = страница
            обрыв[позиция] = 255
            try обрыв.write(to: старый)
            do {
                _ = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы, хранилище: перенос)
                throw Сбой.повтор
            } catch CocoaError.fileReadCorruptFile {}
            guard !FileManager.default.fileExists(atPath: перенос.path) else { throw Сбой.снимок }
        }
        try страница.write(to: старый)
        let путьПереноса = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы, хранилище: перенос)
        let чтение = try FileHandle(forReadingFrom: путьПереноса)
        guard try чтение.read(upToCount: 4096) == страница,
              try Data(contentsOf: старый) == страница else { throw Сбой.снимок }
        try чтение.close()
        enum Запуск: String, CaseIterable { case ввод, сверка, повтор }
        for запуск in Запуск.allCases {
            let новыйВвод = запуск == .ввод
            let путь = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы, хранилище: перенос)
            guard путь == путьПереноса else { throw Сбой.снимок }
            // VZ может удерживать образ после перехода в stopped. Ждём только
            // освобождения блокировки стенда до создания следующего устройства.
            let предел = ContinuousClock.now.advanced(by: .seconds(2))
            while true {
                let fd = open(путь.path, O_RDONLY | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK | O_CLOEXEC)
                if fd >= 0 { close(fd); break }
                let код = errno
                guard код == EWOULDBLOCK, ContinuousClock.now < предел else {
                    throw POSIXError(POSIXErrorCode(rawValue: код) ?? .EIO)
                }
                try await Task.sleep(for: .milliseconds(10))
            }
            let носитель = try ДискРедактора(путь, единый: true)
            var очередь = try ОчередьВвода(диск: путь, создать: false, единый: true)
            // Обработчик VirtIO может пережить остановку гостя и удерживать каталог.
            defer { очередь = ОчередьВвода() }
            guard очередь.пуста == (запуск != .сверка) else { throw Сбой.повтор }
            let настройки = конфигурация(ресурсы, носитель)
            var кадры = 0
            let имя = стенд.appendingPathComponent(запуск.rawValue).path
            let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                имя + ".mp4", имя + ".raw"]) { _, _, _, сектор, заголовок, лист, _ in
                let первый = новыйВвод && кадры == 0
                guard сектор == (первый ? 3 : 5), лист.номер == 0,
                      лист.текст == (первый ? "A" : "A\n") else { return nil }
                кадры += 1
                // После FLUSH пропускаем подтверждение. Следующий гость увидит старое намерение.
                if новыйВвод && !первый { return Data(count: 512) }
                guard очередь.подтвердитьГостя(сектор, заголовок: заголовок) else { return nil }
                if первый {
                    guard let событие = ОчередьВвода.возврат(код: 36, сдвиг: false),
                          очередь.добавить(событие) else { return nil }
                    return очередь.передатьСтраницу()
                }
                return Data(count: 512)
            }
            defer { withExtendedLifetime((устройство, носитель)) {} }
            настройки.customVirtioDevices = [устройство.подключить()]
            try await дождатьсяОстановки(настройки)
            guard кадры == (новыйВвод ? 2 : 1), очередь.пуста == !новыйВвод,
                  try Data(contentsOf: старый) == страница else { throw Сбой.снимок }
        }
        print("Перенос FUMAINP2, Return без подтверждения и два холодных запуска проверены")
        // Две корректные CRC не доказывают согласованность текста.
        for (начало, расходятся) in [(3, true), (7, true), (7, false)] {
            let имя = "пара-\(начало)-\(расходятся)"
            let спор = стенд.appendingPathComponent(имя + ".fumdisk")
            try FileManager.default.copyItem(at: путьПереноса, to: спор)
            let изменение = try FileHandle(forUpdating: спор)
            try изменение.seek(toOffset: 3 * 512)
            guard let пара = try изменение.read(upToCount: 1024), пара.count == 1024 else { throw Сбой.снимок }
            try изменение.seek(toOffset: UInt64(начало * 512))
            for i in 0...1 {
                var запись = Data(пара[(512*i)..<(512*i+512)])
                if расходятся && i == 1 { запись[25] = 66 }
                let номер = начало + i
                withUnsafeBytes(of: UInt32(номер).littleEndian) { запись.replaceSubrange(12..<16, with: $0) }
                запись.resetBytes(in: 20..<24)
                let сумма = запись.withUnsafeBytes { UInt32(crc32(0, $0.bindMemory(to: UInt8.self).baseAddress, 512)) }
                withUnsafeBytes(of: сумма.littleEndian) { запись.replaceSubrange(20..<24, with: $0) }
                try проверитьЗаголовок(запись, 0, i == 0 ? 2 : 1, сектор: номер)
                try изменение.write(contentsOf: запись)
            }
            try изменение.synchronize()
            try изменение.close()
            let конфликт = try ДискРедактора(спор, единый: true)
            let параметры = конфигурация(ресурсы, конфликт)
            var ответы = [ПробаVirtIO.ЛистГостя]()
            let канал = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                стенд.appendingPathComponent(имя + ".mp4").path, стенд.appendingPathComponent(имя + ".raw").path]) {
                _, _, _, _, _, лист, _ in
                ответы.append(лист)
                return Data(count: 512)
            }
            defer { withExtendedLifetime((канал, конфликт)) {} }
            параметры.customVirtioDevices = [канал.подключить()]
            try await дождатьсяОстановки(параметры)
            guard расходятся ? ответы.isEmpty :
                    (ответы.count == 1 && ответы[0].граница == UInt64(начало + 2) && ответы[0].текст == "A\n")
            else { print("Ошибка проверки пары", имя); throw Сбой.снимок }
            print("Копии листа", имя, "ответов", ответы.count)
        }
        try основа.write(to: старый)
        try FileManager.default.createDirectory(at: сеанс, withIntermediateDirectories: false)
        let диск = сеанс.appendingPathComponent("live.fumdisk")
        for отсутствует in [true, false] {
            if !отсутствует { try битый.write(to: диск) }
            do {
                let путь = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы)
                _ = try ДискРедактора(путь, единый: true)
                throw Сбой.повтор
            } catch CocoaError.fileReadCorruptFile {}
            guard FileManager.default.fileExists(atPath: диск.path) != отсутствует,
                  try Data(contentsOf: старый) == основа else { throw Сбой.снимок }
        }
        guard try Data(contentsOf: диск) == битый else { throw Сбой.снимок }
        let постоянный = стенд.appendingPathComponent("поддержка")
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: диск.path)
        do {
            _ = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы, хранилище: постоянный)
            throw Сбой.повтор
        } catch CocoaError.fileReadCorruptFile {}
        guard !FileManager.default.fileExists(atPath: постоянный.path) else { throw Сбой.снимок }
        try FileManager.default.removeItem(at: диск)
        try ДискРедактора.создатьЕдиный(диск, основа: основа)
        do {
            let владелец = try ОчередьВвода(диск: диск, единый: true)
            defer { withExtendedLifetime(владелец) {} }
            do {
                _ = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы, хранилище: постоянный)
                throw Сбой.повтор
            } catch let ошибка as POSIXError where ошибка.code.rawValue == EWOULDBLOCK {}
        }
        guard !FileManager.default.fileExists(atPath: постоянный.path) else { throw Сбой.снимок }
        try FileManager.default.createDirectory(at: постоянный, withIntermediateDirectories: false)
        do {
            _ = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы, хранилище: постоянный)
            throw Сбой.повтор
        } catch CocoaError.fileReadCorruptFile {}
        guard try FileManager.default.contentsOfDirectory(atPath: постоянный.path).isEmpty else { throw Сбой.снимок }
        print("Окно отклонило повреждённый и занятый источники и возврат к прежнему диску")
    }

    private static let длинныйВвод = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuv".utf8)

    static func отдельныйХостГрупп(_ каталог: URL, _ ресурсы: URL, группировать: Bool, обрыв: Bool = false) throws -> Data {
        let имя = обрыв ? "такт-обрыв" : группировать ? "такт-групп" : "такт-одиночный"
        func выполнить(_ действие: String) throws {
            let процесс = Process()
            процесс.executableURL = Bundle.main.executableURL
            процесс.arguments = ["--группы-vm", каталог.path, ресурсы.path, имя, действие]
            try процесс.run()
            процесс.waitUntilExit()
            guard процесс.terminationReason == .exit, процесс.terminationStatus == (обрыв && действие == "запись" ? 73 : 0) else { throw Сбой.повтор }
        }
        try выполнить("запись")
        func прочитать(_ папка: String, до: Int) throws -> Data {
            let файл = каталог.appendingPathComponent(папка).appendingPathComponent("группы.fumdisk")
            let данные = try Data(contentsOf: файл, options: .alwaysMapped)
            guard данные.count >= до * 512 else { throw Сбой.снимок }
            return Data(данные[1024..<(до * 512)])
        }
        let пары = try прочитать(имя, до: обрыв ? 512 : 516)
        try выполнить("продолжение")
        let итог = try прочитать(имя + "-холодный", до: 518)
        guard итог.prefix(пары.count) == пары else { throw Сбой.повтор }
        if обрыв {
            for сектор in 0..<8 {
                try выполнить("сектор-\(сектор)")
                guard try прочитать(имя + "-холодный-сектор-\(сектор)", до: 518) == итог else { throw Сбой.повтор }
            }
            for длина in 0..<4 {
                try выполнить("префикс-\(длина)")
                let повтор = try прочитать(имя + "-холодный-\(длина)", до: 518)
                guard повтор == итог else {
                    print("Ошибка повторной записи", длина, zip(повтор, итог).prefix(while: { $0 == $1 }).count)
                    throw Сбой.повтор
                }
            }
        }
        return итог
    }

    static func продолжитьПослеГрупп(_ стенд: URL, _ ресурсы: URL, сохранено: Int) async throws {
        let диск = стенд.appendingPathComponent("группы.fumdisk")
        let носитель: ДискРедактора
        var очередь: ОчередьВвода
        (носитель, очередь) = try ДискРедактора.подключитьОкно(диск)
        let настройки = конфигурация(ресурсы, носитель)
        let имя = стенд.appendingPathComponent("повтор").path
        let модель = модельСтенда(стенд)
        var связь = ПодключениеХолста(модель: модель)
        var шаг = сохранено - 257
        let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                           имя + ".mp4", имя + ".raw"]) { _, _, _, сектор, заголовок, лист, _ in
            guard шаг < 2, сектор == UInt64(516 + шаг * 2),
                  очередь.подтвердитьГостя(сектор, заголовок: заголовок), очередь.пуста == (шаг >= 0),
                  лист.текст == (шаг == 1 ? "XY" : шаг.isMultiple(of: 2) ? "X" : "") else {
                print("Ошибка повторного запуска групп", шаг, сектор, заголовок, лист.текст)
                return nil
            }
            let время = DispatchTime.now()
            guard связь.принять(лист, свободно: очередь.пуста, изЖурнала: очередь.кадрИзЖурнала,
                               сейчас: время, подключить: { модель }) == nil else { return nil }
            let запрос = связь.принять(лист, свободно: очередь.пуста, сейчас: время + .seconds(1)) { модель }
            guard шаг == 1 ? запрос?.текст == "XY" : запрос == nil else { return nil }
            шаг += 1
            if шаг <= 0 {
                guard var пакет = очередь.передатьСтраницу(группировать: false) else { return nil }
                // При повторе сохраняем тот же видеотакт, что при первой выдаче.
                if !сменитьКадр(после: 256 + шаг) { пакет[3] = 1 }
                return пакет
            }
            if шаг == 2 { return Data(count: 512) }
            var ввод = Data(count: 16)
            ввод[0] = 2
            ввод[8] = 89
            guard очередь.добавить(ввод) else { return nil }
            return очередь.передатьСтраницу(группировать: true)
        }
        defer { withExtendedLifetime((устройство, носитель)) {} }
        настройки.customVirtioDevices = [устройство.подключить()]
        try await дождатьсяОстановки(настройки)
        let образ = try Data(contentsOf: диск, options: .alwaysMapped)
        guard шаг == 2, образ.count >= 520 * 512,
              образ[(518 * 512)..<(520 * 512)].allSatisfy({ $0 == 0 }) else { throw Сбой.повтор }
        print("Холодный запуск групп", стенд.lastPathComponent, "X → XY")
    }

    static func сменитьКадр(после событий: Int) -> Bool {
        событий % 8 == 3 || событий == 256
    }

    private static let обрывыЛиста = ["до", "после", "намерение", "исполнено"]

    private static func сохранёнПрефикс(_ прежний: Data, в текущем: Data) -> Bool {
        текущем.starts(with: прежний)
    }

    private static func пары(_ папка: URL) throws -> Data {
        let файл = try FileHandle(forReadingFrom: папка.appendingPathComponent("лист.fumdisk"))
        defer { try? файл.close() }
        try файл.seek(toOffset: 1024)
        guard let данные = try файл.read(upToCount: 3072), данные.count == 3072 else { throw Сбой.снимок }
        return данные
    }

    static func проверитьСменуЛиста(_ ресурсы: URL) async throws {
        let стенд = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: стенд, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: стенд) }
        try await тактСменыЛиста(стенд, ресурсы, "непрерывно")
        let образец = try пары(стенд)
        var подмена = образец
        подмена[32] ^= 1
        подмена[544] ^= 1
        guard !сохранёнПрефикс(образец.prefix(2048), в: подмена) else {
            print("Пропущена подмена обеих копий")
            throw Сбой.снимок
        }
        for обрыв in обрывыЛиста {
            var прежние = Data()
            let папка = стенд.appendingPathComponent(обрыв)
            try FileManager.default.createDirectory(at: папка, withIntermediateDirectories: false)
            for этап in [обрыв, обрыв == "исполнено" ? "принять" : "открытие", "сверка"] {
                let процесс = Process()
                процесс.executableURL = Bundle.main.executableURL
                процесс.arguments = ["--лист-vm", папка.path, ресурсы.path, этап]
                try процесс.run()
                процесс.waitUntilExit()
                guard процесс.terminationReason == .exit, процесс.terminationStatus == (этап == обрыв ? 73 : 0)
                else { throw Сбой.повтор }
                let длина = этап == обрыв && обрыв != "исполнено" ? 2048 : 3072
                let текущие = try пары(папка).prefix(длина)
                guard сохранёнПрефикс(прежние, в: текущие), текущие == образец.prefix(длина)
                else { throw Сбой.снимок }
                прежние = текущие
            }
            print("Обрыв листа", обрыв, "— один X на втором листе, три пары совпали")
        }
    }

    static func тактСменыЛиста(_ стенд: URL, _ ресурсы: URL, _ этап: String) async throws {
        let диск = стенд.appendingPathComponent("лист.fumdisk")
        let повтор = этап == "открытие" || этап == "сверка" || этап == "принять"
        if !повтор {
            try ДискРедактора.создатьЕдиный(диск, основа: Data(contentsOf: ресурсы.appendingPathComponent("Resources/seed.raw")))
        }
        let носитель: ДискРедактора
        var очередь: ОчередьВвода
        (носитель, очередь) = try ДискРедактора.подключитьОкно(диск)
        if !повтор {
            guard let лист = ОчередьВвода.возврат(код: 36, сдвиг: true) else { throw Сбой.повтор }
            var x = Data(count: 16)
            x[0] = 2
            x[8] = 88
            guard очередь.добавитьГруппу([x, лист, x]) else { throw Сбой.повтор }
        }
        let настройки = конфигурация(ресурсы, носитель)
        let имя = стенд.appendingPathComponent(этап).path
        let модель = модельСтенда(стенд)
        var связь = ПодключениеХолста(модель: модель)
        let время = DispatchTime.now()
        var шаг = повтор ? (этап == "открытие" ? 1 : 2) : 0
        var опубликовано = Data()
        let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                           имя + ".mp4", имя + ".raw"]) { _, _, _, сектор, заголовок, состояние, _ in
            guard шаг < 3, сектор == [2, 6, 8][шаг],
                  состояние.номер == (шаг == 0 ? 0 : 1),
                  состояние.текст == (шаг == 2 ? "X" : "") else { return nil }
            guard let данные = try? пары(стенд), сохранёнПрефикс(опубликовано, в: данные) else { return nil }
            опубликовано = данные.prefix([0, 2048, 3072][шаг])
            if (шаг == 1 && этап == "до") || (шаг == 2 && этап == "исполнено") { _exit(73) }
            guard очередь.подтвердитьГостя(сектор, заголовок: заголовок) else { return nil }
            if шаг == 1 && этап == "после" { _exit(73) }
            defer { шаг += 1 }
            _ = связь.принять(состояние, свободно: очередь.пуста, изЖурнала: очередь.кадрИзЖурнала, сейчас: время) { модель }
            if шаг == 2 {
                let запрос = связь.принять(состояние, свободно: true, сейчас: время + .seconds(1)) { модель }
                guard очередь.пуста, повтор ? запрос == nil : запрос?.текст == "X" else {
                    print("Неверный допуск после восстановления", этап, запрос != nil)
                    return nil
                }
                return Data(count: 512)
            }
            guard var пакет = очередь.передатьСтраницу(группировать: true),
                  пакет.count == (шаг == 0 || повтор ? 4608 : 512), пакет[4] == (шаг == 0 ? 1 : 0) else { return nil }
            if шаг == 1 && этап == "намерение" { _exit(73) }
            пакет[3] = 1
            return пакет
        }
        defer { withExtendedLifetime((устройство, носитель)) {} }
        настройки.customVirtioDevices = [устройство.подключить()]
        try await дождатьсяОстановки(настройки)
        guard шаг == 3 else { throw Сбой.повтор }
        if !повтор { print("VirtIO X, Shift+Return, X — пустой лист подтверждён перед X, одна страница") }
    }

    @MainActor private final class ПробаОкна {
        let окно: NSWindow
        let слой = CAMetalLayer()
        let очередь: MTLCommandQueue
        let конвейер: MTLComputePipelineState
        let фон: MTLBuffer
        var основа: MTLBuffer?
        var начало = 0.0
        var подтверждение = 0.0
        let показ = OSAllocatedUnfairLock(initialState: [Int: Double]())
        nonisolated let показан = DispatchSemaphore(value: 0)

        init() async throws {
            guard NSApplication.shared.activationPolicy() == .accessory || NSApplication.shared.setActivationPolicy(.accessory),
                  let gpu = MTLCreateSystemDefaultDevice(), let команды = gpu.makeCommandQueue(),
                  let видео = gpu.makeBuffer(length: 1228800) else { throw Сбой.контраст }
            очередь = команды
            фон = видео
            конвейер = try await КомпозицияMetal.создать(gpu)
            окно = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 800, height: 570),
                            styleMask: [.titled], backing: .buffered, defer: false)
            окно.title = "FUMOS — проверка первого штриха"
            окно.isReleasedWhenClosed = false
            слой.device = gpu
            слой.pixelFormat = .bgra8Unorm
            слой.framebufferOnly = false
            окно.contentView?.layer = слой
            окно.contentView?.wantsLayer = true
            окно.center()
            окно.orderFrontRegardless()
            слой.drawableSize = CGSize(width: 1600, height: 1140)
            CATransaction.flush()
            // Прогрев слоя до запуска гостя, вне измеряемого ввода.
            кадр(Data(count: 384000), проба: false)
            основа = nil
            try await Task.sleep(for: .milliseconds(150))
        }

        func кадр(_ текст: Data, проба: Bool, актуален: () -> Bool = { true }) {
            guard подтверждение == 0 else { return }
            let номер = проба ? 1 : основа == nil ? 0 : 2
            if номер == 1 { начало = CACurrentMediaTime() }
            if номер == 2 { подтверждение = CACurrentMediaTime() }
            guard let полотно = слой.nextDrawable(), let команда = очередь.makeCommandBuffer(),
                  let код = команда.makeComputeCommandEncoder(),
                  let маска = текст.withUnsafeBytes({ очередь.device.makeBuffer(bytes: $0.baseAddress!, length: $0.count) })
            else { return }
            КомпозицияMetal.наложить(код, конвейер, фон, маска, полотно.texture, сохранено: проба ? основа : nil)
            if номер == 0 { основа = маска }
            guard актуален() else { return }
            полотно.addPresentedHandler { [показ, показан] кадр in
                let момент = кадр.presentedTime
                показ.withLock { $0[номер] = момент }
                if номер == 1 && момент > 0 { показан.signal() }
            }
            команда.present(полотно)
            команда.commit()
        }

        func проверить() throws {
            let времена = показ.withLock { $0 }
            print("Метки окна", времена, начало, подтверждение)
            guard let серый = времена[1], let тёмный = времена[2],
                  начало > 0, серый >= начало,
                  подтверждение > начало, тёмный >= подтверждение, тёмный > серый else { throw Сбой.контраст }
            print("Metal окно мс от получения маски до серого, подтверждения и тёмного",
                  [серый, подтверждение, тёмный].map { ($0 - начало) * 1000 })
        }
    }
    static func проверитьТактГрупп(_ каталог: URL, _ ресурсы: URL, группировать: Bool, поОдной: Bool = false, обрыв: Bool = false, параллельно: URL? = nil) async throws -> Data {
        let имяРежима = обрыв ? "такт-обрыв" : группировать ? "такт-групп" : "такт-одиночный"
        let стенд = каталог.appendingPathComponent(имяРежима + (поОдной ? "-по-одной" : ""))
        try FileManager.default.createDirectory(at: стенд, withIntermediateDirectories: false)
        let диск = стенд.appendingPathComponent("группы.fumdisk")
        try ДискРедактора.создатьЕдиный(диск, основа: Data(contentsOf: каталог.appendingPathComponent("live.raw")))
        let носитель = try ДискРедактора(диск, единый: true)
        var очередь = try ОчередьВвода(диск: диск, единый: true)
        defer { очередь = ОчередьВвода() }
        let вход = (0..<257).map { i in
            var запись = Data(count: 16)
            запись[0] = i.isMultiple(of: 2) ? 2 : 5
            запись[8] = i.isMultiple(of: 2) ? 88 : 42
            return запись
        }
        if !поОдной {
            for запись in вход {
                guard очередь.добавить(запись) else { throw Сбой.снимок }
            }
        }
        let профиль = поОдной && ProcessInfo.processInfo.environment["FUMA_GUEST_TIMING"] == "1"
        let пробаМаски = профиль && ProcessInfo.processInfo.environment["FUMA_PREVIEW"] == "1"
        let черновики = ОчередьЧерновика()
        let барьер = ProcessInfo.processInfo.environment["FUMA_PREWRITE_PROBE"] == "1"
        let окно = пробаМаски && ProcessInfo.processInfo.environment["FUMA_WINDOW_PROBE"] == "1"
            ? try await ПробаОкна() : nil
        defer { окно?.окно.close() }
        let черновик = OSAllocatedUnfairLock(initialState: (маска: Data(), начало: UInt64(0), интервалы: [UInt64](), ошибка: false))
        let границы = OSAllocatedUnfairLock(initialState: [UInt64]())
        let ряды = OSAllocatedUnfairLock(initialState: [[UInt64]]())
        var задержки = [UInt64]()
        var стартКлавиши: UInt64 = 0
        var добавлено: UInt64 = 0, выдано: UInt64 = 0
        var этапы = [[UInt64]]()
        этапы.reserveCapacity(вход.count)
        let настройки = конфигурация(ресурсы, носитель)
        let имя = стенд.appendingPathComponent("ввод").path
        var событий = 0, групп = 0, страниц = 0, ожидаемый = 0
        var начало: UInt64 = 0, конец: UInt64 = 0
        var готово = false
        let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                           имя + ".mp4", имя + ".raw"]) { @Sendable _, кадр, _, сектор, заголовок, лист, _ in
            let получено = DispatchTime.now().uptimeNanoseconds
            return DispatchQueue.main.sync {
                let наГлавной = DispatchTime.now().uptimeNanoseconds
                // Гость уже сбросил четыре пары. Хост ещё не записал подтверждение.
                if обрыв && событий == 255 {
                    guard сектор == 512, лист.текст == "X", групп == 64 else { return nil }
                    _exit(73)
                }
                if let параллельно, событий == 0 || событий == 32 {
                    let имена = try? FileManager.default.contentsOfDirectory(atPath: параллельно.path)
                    let активен = имена?.contains { $0.hasPrefix(".гость-") } == true
                    print("Проба цикла при событии", событий, активен)
                    guard активен else { return nil }
                }
                if событий == 0 { начало = DispatchTime.now().uptimeNanoseconds }
                let доПодтверждения = DispatchTime.now().uptimeNanoseconds
                guard кадр == ожидаемый, сектор == UInt64(2 + 2 * событий),
                      очередь.подтвердитьГостя(сектор, заголовок: заголовок) else { return nil }
                let подтверждение = DispatchTime.now().uptimeNanoseconds
                if поОдной && событий > 0 {
                    guard очередь.пуста, стартКлавиши > 0, лист.текст == (событий.isMultiple(of: 2) ? "" : "X")
                    else { return nil }
                    задержки.append(подтверждение - стартКлавиши)
                    let точки = [стартКлавиши, добавлено, выдано, получено, наГлавной, доПодтверждения, подтверждение]
                    guard точки.elementsEqual(точки.sorted()) else { return nil }
                    этапы.append(zip(точки.dropFirst(), точки).map { $0 - $1 })
                }
                if событий == 257 {
                    конец = подтверждение
                    готово = очередь.пуста && лист.текст == "X"
                    return Data(count: 512)
                }
                if поОдной {
                    стартКлавиши = DispatchTime.now().uptimeNanoseconds
                    guard очередь.добавить(вход[событий]) else { return nil }
                    добавлено = DispatchTime.now().uptimeNanoseconds
                }
                guard var пакет = очередь.передатьСтраницу(группировать: группировать) else { return nil }
                let n = Int(пакет[4]) + 1
                guard n == (поОдной || !группировать ? 1 : событий == 0 ? 3 : событий >= 255 ? 1 : 4),
                      (пакет.count == 4608) == (поОдной || событий == 0 || событий == 256) else { return nil }
                if пакет.count == 4608 { страниц += 1 }
                // Один и тот же поток видеотактов для обоих вариантов выдачи.
                if сменитьКадр(после: событий) { ожидаемый = (ожидаемый + 1) % 12 }
                else { пакет[3] = 1 }
                событий += n
                групп += 1
                if профиль { пакет[504] = 0xa7; if пробаМаски { пакет[505] = 7 } }
                if поОдной { выдано = DispatchTime.now().uptimeNanoseconds }
                return пакет
            }
        }
        if профиль {
            if пробаМаски {
                устройство.черновик = { @Sendable маска in
                    if let окно, черновик.withLock({ $0.интервалы.isEmpty }) {
                        черновики.передать { окно.кадр(маска, проба: true, актуален: $0) }
                        // Только стенд удерживает ответ гостю до фактического показа.
                        if барьер && окно.показан.wait(timeout: .now() + .seconds(1)) != .success {
                            черновик.withLock { $0.ошибка = true }
                        }
                    }
                    черновик.withLock { запись in
                        if !запись.маска.isEmpty { запись.ошибка = true }
                        запись.маска = маска
                        запись.начало = DispatchTime.now().uptimeNanoseconds
                    }
                }
            }
            устройство.границаМаски = { @Sendable _ in
                let момент = DispatchTime.now().uptimeNanoseconds
                границы.withLock { $0.append(момент) }
            }
            устройство.извлечьМетки = { @Sendable блок in
                if пробаМаски {
                    let покрытие = блок.dropFirst(272)
                    if let окно, черновик.withLock({ $0.интервалы.isEmpty }) {
                        черновики.подтвердить()
                        DispatchQueue.main.sync { окно.кадр(Data(покрытие), проба: false) }
                    }
                    черновик.withLock { запись in
                        guard !запись.маска.isEmpty else { return }
                        if запись.маска != покрытие { запись.ошибка = true }
                        запись.интервалы.append(DispatchTime.now().uptimeNanoseconds - запись.начало)
                        запись.маска = Data()
                    }
                }
                guard блок[17] <= 182 else { return }
                let ряд = прочитатьМетки(блок)
                if ряд[0] != 0 { ряды.withLock { $0.append(ряд) } }
                блок.resetBytes(in: 200..<272)
            }
        }
        defer { withExtendedLifetime((устройство, носитель)) {} }
        настройки.customVirtioDevices = [устройство.подключить()]
        try await дождатьсяОстановки(настройки)
        try окно?.проверить()
        if пробаМаски {
            let итог = черновик.withLock { $0 }
            guard итог.маска.isEmpty, !итог.ошибка, итог.интервалы.count == групп else { throw Сбой.повтор }
            print("Предварительные маски VirtIO", групп, "максимальное опережение нс", итог.интервалы.max() ?? 0)
        }
        var сведения = stat()
        guard готово, групп == (группировать && !поОдной ? 66 : 257), страниц == (поОдной ? 257 : 2), конец > начало,
              stat(диск.path, &сведения) == 0 else { throw Сбой.повтор }
        let образ = try Data(contentsOf: диск, options: .alwaysMapped)
        let граница = 1024 + событий * 1024
        guard образ.count >= граница + 1024, образ[граница..<(граница + 1024)].allSatisfy({ $0 == 0 })
        else { throw Сбой.снимок }
        if поОдной {
            guard задержки.count == вход.count else { throw Сбой.повтор }
            guard этапы.count == вход.count, let максимум = задержки.max() else { throw Сбой.повтор }
            let метки = ряды.withLock { $0 }
            let очередьVM = границы.withLock { $0 }
            if профиль {
                print("Метки VirtIO", метки.count, очередьVM.count)
                guard метки.count == вход.count, очередьVM.count >= 2 * вход.count + 1 else { throw Сбой.повтор }
            }
            for (номер, части) in этапы.enumerated() {
                let всего = задержки[номер]
                guard части.reduce(0, +) == всего else { throw Сбой.повтор }
                if профиль {
                    let ряд = метки[номер]
                    let отдано = очередьVM[2 * номер + 1], принято = очередьVM[2 * номер + 2]
                    guard ряд[6] > 0, ряд.prefix(6).elementsEqual(ряд.prefix(6).sorted()),
                          принято >= отдано, принято - отдано <= части[2] else { throw Сбой.повтор }
                    let гость = (1...5).map { (ряд[$0] - ряд[$0 - 1]) * 1_000_000_000 / ряд[6] }
                    if всего == максимум || всего >= 50_000_000 {
                        print("Границы VirtIO", номер + 1, "нс адаптер", части[2] - (принято - отдано),
                              "между запросами", принято - отдано, "гость", гость)
                    }
                }
                if всего == максимум || всего >= 50_000_000 {
                    print("Пик ввода", номер + 1, "нс", всего,
                          "добавление, выдача, оборот VirtIO, ожидание главной очереди, проверка, подтверждение", части)
                }
            }
            let первые = задержки.prefix(32).sorted()
            print("Первые 32 события VirtIO нс p50", первые[15], "p95", первые[30], "max", первые[31])
            задержки.sort()
            print("Клавиша VirtIO группировка", группировать, "нс p50", задержки[128],
                  "p95", задержки[244], "max", задержки[256])
        }
        print("Такт групп VirtIO", событий, групп, страниц, "нс", конец - начало,
              "длина", сведения.st_size, "выделено", сведения.st_blocks * 512)
        return Data(образ[1024..<граница])
    }

    static func запуститьХост() async throws {
        let каталог = URL(fileURLWithPath: CommandLine.arguments[2])
        let ресурсы = URL(fileURLWithPath: CommandLine.arguments[3])
        guard let шаг = Int(CommandLine.arguments[4]), (0...2).contains(шаг) else { throw Сбой.загрузка }
        let рисунок = CommandLine.arguments.last == "FUMA1"
        let доРазрешения = CommandLine.arguments[5] == "1"
        guard let сохранено = Int(CommandLine.arguments[6]), [0, 1, 2, 25].contains(сохранено) else { throw Сбой.загрузка }
        let ввод = сохранено == 25 ? длинныйВвод : Array("ABC".utf8)
        let конец = UInt64(2 + 2 * ввод.count)
        let единый = CommandLine.arguments[7] == "1"
        guard let длина = Int(CommandLine.arguments[8]), (0...3).contains(длина) else { throw Сбой.загрузка }
        let восстановлено = шаг == 2 && единый && сохранено == 0 && !доРазрешения ? длина : ввод.count
        let сборка = шаг == 2 ? каталог.appendingPathComponent("новая-сборка") : каталог
        let постоянный = каталог.appendingPathComponent("поддержка")
        let диск = единый ? try ОчередьВвода.дискОкна(сборка, ресурсы: ресурсы,
                                                        хранилище: шаг == 0 ? nil : постоянный)
                           : каталог.appendingPathComponent("live.raw")
        if единый && шаг > 0 && диск != постоянный.appendingPathComponent("live.fumdisk") {
            print("Ошибка привязки к сборке")
            throw Сбой.снимок
        }
        var эталонРоста: Data?
        if единый && шаг == 1 {
            let исходный = каталог.appendingPathComponent("FUMOS/live.fumdisk")
            let до = try Data(contentsOf: исходный, options: .alwaysMapped)
            let после = try Data(contentsOf: диск, options: .alwaysMapped)
            if сохранено == 0 {
                let i = до.count - 4096 + 5 * 49
                guard доРазрешения || (getxattr(диск.path, "org.fum-lab.fumos.input-intent-v1", nil, 0, 0, 0) == -1 && errno == ENOATTR),
                      до.count == после.count, до[..<i] == после[..<i],
                      до[i..<(i + 49)] == Data(count: 49), после[i] == 1, после[i + 9] == 67,
                      до[(i + 49)...] == после[(i + 49)...] else {
                    print("Ошибка переноса последней клавиши без атрибута")
                    throw Сбой.снимок
                }
                if доРазрешения {
                    // Второй обрыв уже на перенесённом диске перед подключением VZ.
                    эталонРоста = try Data(contentsOf: диск)
                    let раздел = Int(ДискРедактора.разделВвода)
                    guard после.count == раздел + 8192,
                          после[4096..<раздел].allSatisfy({ $0 == 0 }) else { throw Сбой.снимок }
                    var хвост = Data(после[раздел...])
                    хвост.replaceSubrange((i - раздел)..<(i - раздел + 49), with: Data(count: 49))
                    let образ = try FileHandle(forUpdating: диск)
                    try образ.seek(toOffset: 4096)
                    try образ.write(contentsOf: хвост)
                    try образ.truncate(atOffset: 12288)
                    try образ.synchronize()
                    try образ.close()
                    let малый = try Data(contentsOf: диск)
                    let каталогДиска = диск.deletingLastPathComponent()
                    let чужой = каталогДиска.appendingPathComponent(".fum-" + UUID().uuidString)
                    try Data([42]).write(to: чужой, options: .withoutOverwriting)
                    func состав() throws -> Set<String> {
                        Set(try FileManager.default.contentsOfDirectory(atPath: каталогДиска.path))
                    }
                    let исходные = try состав()
                    var прерванная: URL?
                    defer {
                        if let файл = прерванная {
                            unlink(файл.path)
                            rmdir(файл.deletingLastPathComponent().path)
                        }
                    }
                    for (фаза, код) in [("подготовка", Int32(76)), ("до", Int32(74)), ("до", Int32(74)), ("после", Int32(75))] {
                        let процесс = Process()
                        процесс.executableURL = Bundle.main.executableURL
                        процесс.arguments = ["--обрыв-замены", диск.path, фаза]
                        let канал = Pipe()
                        if код == 76 { процесс.standardOutput = канал }
                        try процесс.run()
                        процесс.waitUntilExit()
                        guard процесс.terminationReason == .exit, процесс.terminationStatus == код,
                              try Data(contentsOf: диск, options: .alwaysMapped) == (фаза == "после" ? после : малый)
                        else { print("Ошибка обрыва замены", фаза, процесс.terminationStatus); throw Сбой.снимок }
                        if код == 76 {
                            let адрес = try канал.fileHandleForReading.readToEnd() ?? Data()
                            let файл = URL(fileURLWithPath: String(decoding: адрес, as: UTF8.self))
                            guard файл.lastPathComponent == "growth.fumdisk",
                                  try Data(contentsOf: файл) == малый else {
                                print("Ошибка подготовки, занято рабочее имя")
                                throw Сбой.снимок
                            }
                            прерванная = файл
                            guard try состав() == исходные else { throw Сбой.снимок }
                        }
                        let имена = try состав()
                        let остаток = имена.subtracting(исходные)
                        print("Рост, обрыв", фаза, "rename", код, "временных копий", остаток.count)
                        guard исходные.isSubset(of: имена), try Data(contentsOf: чужой) == Data([42]),
                              остаток.count == (фаза == "до" ? 1 : 0) else { throw Сбой.снимок }
                        if let имя = остаток.first {
                            let путь = каталогДиска.appendingPathComponent(имя)
                            let резерв = каталогДиска.appendingPathComponent(UUID().uuidString)
                            let фм = FileManager.default
                            try фм.moveItem(at: путь, to: резерв)
                            try фм.copyItem(at: резерв, to: путь)
                            let подмена = try FileHandle(forUpdating: путь)
                            try подмена.truncate(atOffset: 17)
                            try подмена.close()
                            let байты = try Data(contentsOf: путь)
                            guard getxattr(путь.path, "org.fum-lab.fumos.growth-v1", nil, 0, 0, 0) > 0
                            else { throw Сбой.снимок }
                            do {
                                _ = try ДискРедактора(диск, единый: true)
                                throw Сбой.снимок
                            } catch CocoaError.fileWriteFileExists {}
                            guard try Data(contentsOf: путь) == байты, try Data(contentsOf: диск) == малый
                            else { throw Сбой.снимок }
                            try фм.removeItem(at: путь)
                            try фм.moveItem(at: резерв, to: путь)
                            print("Рост отклонил подмену с перенесённой меткой")
                        }
                    }
                }
            } else if до != после { throw Сбой.снимок }
        }
        let тесный = шаг == 1 && сохранено == 25 ? try Data(contentsOf: диск) : nil
        let файл = try ДискРедактора(диск, единый: единый)
        if let эталонРоста {
            guard removexattr(диск.path, "org.fum-lab.fumos.input-intent-v1", 0) == 0,
                  try Data(contentsOf: диск, options: .alwaysMapped) == эталонРоста
            else { print("Ошибка восстановления C при росте диска"); throw Сбой.снимок }
            print("Рост с обрывом C, весь образ совпал без атрибута", эталонРоста.count)
        }
        if let тесный {
            let новый = try Data(contentsOf: диск, options: .alwaysMapped)
            let граница = 7 * 4096
            let сдвиг = Int(выдачаРедактора[1])
            guard новый.count == тесный.count + сдвиг,
                  новый.prefix(граница) == тесный.prefix(граница),
                  новый[граница..<(граница + сдвиг)].allSatisfy({ $0 == 0 }),
                  новый.dropFirst(граница + сдвиг) == тесный.dropFirst(граница)
            else { throw Сбой.снимок }
        }
        var очередь = try ОчередьВвода(диск: диск, создать: шаг == 0, единый: единый)
        if шаг == 2 && единый {
            let ожидаемыйСектор = UInt64(2 + 2 * восстановлено)
            // Проверяем первое сообщение нового подключения до запуска настоящего гостя.
            let версия = UInt64(0x52) << 56
            guard очередь.пуста == (сохранено != 0 || доРазрешения),
                  !очередь.подтвердитьГостя(ожидаемыйСектор - 2, заголовок: версия | (ожидаемыйСектор - 2)),
                  !очередь.подтвердитьГостя(конец + 2, заголовок: версия | (конец + 2)),
                  !очередь.подтвердитьГостя(конец, заголовок: версия | (конец - 2))
            else {
                FileHandle.standardError.write(Data("Ошибка границы пустой очереди\n".utf8))
                throw Сбой.повтор
            }
        }
        if шаг == 0 {
            for код in ввод {
                var событие = Data(count: 16)
                событие[0] = 2
                событие[8] = код
                guard очередь.добавить(событие) else { throw Сбой.снимок }
            }
        }
        // Ещё нет ни одной выдачи, виртуальная машина не запущена.
        if шаг == 0 && единый && сохранено == 0 { _exit(73) }
        let настройки = конфигурация(ресурсы, файл)
        let имя = каталог.appendingPathComponent(String(шаг)).path
        var отправлено = 0
        var завершено = false
        var маскаОтвета: Data?
        var ждёмХолст = false
        var проверкаДопуска = 0
        var маскаДоДопуска: Data?
        var объёмДопуска = 0
        let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                              имя + ".mp4", имя + ".raw"]) { _, кадр, маска, сектор, заголовок, лист, холст in
            if ждёмХолст {
                маскаОтвета = холст
                завершено = холст != nil && сектор == конец && очередь.актуальныйОтвет(для: лист) != nil
                return Data(count: 512)
            }
            let смена = единый && шаг == 2 && сохранено != 25 && доРазрешения
            let быстрыйВвод = сохранено == 25 && доРазрешения
            let событий = [0, сохранено, восстановлено][шаг] + отправлено
            let тактовABC = (шаг == 2 && восстановлено > 0 ? 1 : 0) + (отправлено > 0 ? 1 : 0)
            let ожидаемыйКадр = единый && сохранено == 0 ? (доРазрешения ? 0 : тактовABC)
                : смена ? 0 : (быстрыйВвод ? событий / 3 : событий) % 12
            guard кадр == ожидаемыйКадр else {
                FileHandle.standardError.write(Data("Ошибка кадра после запуска \(шаг) получен \(кадр) ожидался \(ожидаемыйКадр)\n".utf8))
                return Data(count: 512)
            }
            let начало: UInt64 = [2, UInt64(2 + 2 * сохранено), UInt64(2 + 2 * восстановлено)][шаг]
            guard сектор == начало + UInt64(2 * отправлено),
                  заголовок == (UInt64(0x52) << 56 | UInt64(отправлено) << 48 | сектор)
            else { return nil }
            // Процесс с работающей VM исчезает после FLUSH буквы A или B, до подтверждения хостом.
            if шаг == 0 && отправлено == сохранено && !доРазрешения { _exit(71) }
            let группа = единый && шаг == 1 && сохранено == 0
            // Завершаем процесс после возврата гостя с диска, до решения хоста по всей группе.
            if группа && !доРазрешения && отправлено == 3 { _exit(74) }
            guard очередь.подтвердитьГостя(сектор, заголовок: заголовок) else { return nil }
            let хвост = шаг == 2 && восстановлено < ввод.count
            if var пакет = очередь.передатьСтраницу(группировать: группа || хвост) {
                if группа || хвост {
                    let от = хвост ? восстановлено : 0
                    guard отправлено == 0, пакет.count == 4608, Int(пакет[4]) + 1 == ввод.count - от,
                          пакет[520] == ввод[от] else { return nil }
                }
                if (группа && доРазрешения) || (быстрыйВвод && (событий + 1) % 3 != 0) { пакет[3] = 1 }
                // Альтернативный обрыв после записи намерения A или C, до разрешения гостю.
                if шаг == 0 && отправлено == сохранено && доРазрешения && пакет.count == (сохранено == 0 ? 4608 : 512) { _exit(72) }
                if шаг == 1 && отправлено == 0 {
                    guard пакет.count == 4608, пакет[1] == 0, пакет[2] == UInt8(ввод.count - сохранено - 1), пакет[520] == ввод[сохранено] else { return nil }
                }
                отправлено += Int(пакет[4]) + 1
                return пакет
            }
            if группа && отправлено == 3 { print("Группа VirtIO ABC подтверждена") }
            if единый && сохранено == 25 {
                let чужой = ПробаVirtIO.ЛистГостя(граница: конец - 2, номер: лист.номер, текст: лист.текст)
                guard !очередь.отметитьЗапрос(чужой), лист.текст.utf8.elementsEqual(ввод),
                      очередь.отметитьЗапрос(лист) == (шаг == 1 && проверкаДопуска == 0),
                      очередь.границаЗапроса == конец,
                      !очередь.отметитьЗапрос(лист) else { return nil }
                guard let байты = очередь.входХолста,
                      let запрос = try? ModelStepJSON.decodeRequest(байты),
                      запрос.messages.map(\.role) == [.system, .user],
                      запрос.messages.last?.content.utf8.elementsEqual(ввод) == true,
                      запрос.provider == CodexCLIContinuation.descriptor,
                      (try? ModelStepJSON.encodeRequest(запрос)) == байты else { return nil }
                let текст = рисунок
                    ? "FUMA1 [[[0,20,20],[1,120,20],[1,120,80],[1,20,80],[3]],[[0,200,200],[2,300,0,400,200],[3]]]"
                    : "Ответ тестового адаптера"
                if шаг == 1 {
                    if проверкаДопуска == 0 { маскаДоДопуска = маска }
                    if проверкаДопуска > 0 {
                        guard лист.байтДопуска == 272, маска.count == 384000, маскаДоДопуска == маска else {
                            print("Ошибка размера допуска", лист.байтДопуска, маска.count)
                            return Data(count: 512)
                        }
                        объёмДопуска += лист.байтДопуска
                        let индекс = проверкаДопуска % 16
                        let решение = индекс == 0 || индекс == 15 ? 1 : 0
                        guard лист.допускПодготовки == UInt8(2 * индекс + решение),
                              очередь.разрешилГость(лист) == (индекс == 0) else { return nil }
                    }
                    if проверкаДопуска < 16 {
                        проверкаДопуска += 1
                        if проверкаДопуска == 16 { return очередь.запросДопуска() }
                        return Data([6, UInt8(проверкаДопуска)]) + Data(count: 510)
                    }
                    print("Решения гостя через VirtIO", проверкаДопуска, "байт", объёмДопуска)
                    guard очередь.разрешилГость(лист), очередь.начатьВызов() == запрос else { return nil }
                    if !доРазрешения {
                        func ответ(_ хеш: String) -> ModelStepResponse {
                            .init(schemaVersion: 1, invocationID: запрос.invocationID, inputSHA256: хеш,
                                  provider: запрос.provider, status: "completed", output: .init(content: текст, finishReason: "stop"),
                                  metrics: .init(inputBytes: запрос.messages.reduce(0) { $0 + $1.content.utf8.count }, outputBytes: текст.utf8.count))
                        }
                        guard let хеш = try? ModelStepJSON.inputSHA256(for: запрос),
                              !очередь.завершитьВызов(ответ("чужой")),
                              очередь.завершитьВызов(ответ(хеш)),
                              !очередь.завершитьВызов(ответ(хеш)) else { return nil }
                    }
                }
                guard очередь.начатьВызов() == nil,
                      очередь.вызовНачат,
                      очередь.ответХолста?.output.content == (доРазрешения ? nil : текст) else { return nil }
                let ожидаемаяИстория: ОчередьВвода.ИсторияВызова
                if let ответ = очередь.ответХолста {
                    ожидаемаяИстория = .завершён(запрос, ответ)
                } else {
                    ожидаемаяИстория = .исходНеизвестен(запрос)
                }
                do {
                    guard try очередь.история(вызов: запрос.invocationID) == ожидаемаяИстория else {
                        FileHandle.standardError.write(Data("Ошибка сравнения истории\n".utf8))
                        return nil
                    }
                } catch {
                    FileHandle.standardError.write(Data("Ошибка истории шага \(шаг) — \(error)\n".utf8))
                    return nil
                }
                print("Вызов холста", шаг, доРазрешения ? "исход неизвестен" : "ответ сохранён")
                func пакетДля(_ кандидат: ПробаVirtIO.ЛистГостя) -> Data? {
                    очередь.пакетХолста(для: кандидат)
                }
                let другой = ПробаVirtIO.ЛистГостя(граница: конец, номер: (лист.номер + 1) % 7, текст: лист.текст)
                let правка = ПробаVirtIO.ЛистГостя(граница: конец, номер: лист.номер, текст: лист.текст + "!")
                let версия = очередь.версияЖурнала
                guard пакетДля(другой) == nil, пакетДля(правка) == nil, пакетДля(чужой) == nil,
                      (пакетДля(лист) != nil) == !доРазрешения, очередь.версияЖурнала == версия else {
                    FileHandle.standardError.write(Data("Ошибка привязки ответа к листу на шаге \(шаг)\n".utf8))
                    return nil
                }
                if let пакет = пакетДля(лист) {
                    ждёмХолст = true
                    return пакет
                }
            }
            завершено = очередь.пуста && сектор == конец
            return Data(count: 512)
        }
        defer { withExtendedLifetime((устройство, файл)) {} }
        настройки.customVirtioDevices = [устройство.подключить()]
        try await дождатьсяОстановки(настройки)
        if единый && сохранено == 25 && !доРазрешения {
            guard let маскаОтвета, маскаОтвета.count == 1600 * 760, маскаОтвета.contains(where: { $0 > 200 }) else { throw Сбой.контраст }
            if рисунок {
                func точка(_ x: Int, _ y: Int) -> UInt8 { маскаОтвета[(140 + y) * 1600 + 440 + x] }
                guard точка(20, 20) == 255, точка(119, 79) == 255, точка(120, 79) == 0,
                      точка(20, 80) == 0, точка(300, 99) == 0, точка(300, 110) == 255,
                      точка(300, 201) == 0, точка(20, 440) == 0 else { throw Сбой.контраст }
                print("Контуры FUMA1 в госте", шаг)
            } else if !маскаОтвета.dropFirst(40 * 1600).allSatisfy({ $0 == 0 }) { throw Сбой.контраст }
            try await проверитьMetal(Data(count: 384000), масштаб: 20, ответ: маскаОтвета)
            let эталон = каталог.appendingPathComponent("маска-стенда")
            if шаг == 1 { try маскаОтвета.write(to: эталон, options: .withoutOverwriting) }
            else { guard try Data(contentsOf: эталон) == маскаОтвета else { throw Сбой.повтор } }
            if шаг == 2 {
                let исходный = String(decoding: ввод, as: UTF8.self)
                guard let результат = очередь.ответХолста else { throw Сбой.повтор }
                for i in 0...4 {
                    let копия = каталог.appendingPathComponent("контекст-\(i).fumdisk")
                    try FileManager.default.copyItem(at: диск, to: копия)
                    var ветка = try ОчередьВвода(диск: копия, единый: true)
                    let клавиша = Data([2] + Array(repeating: 0, count: 7) + [65] + Array(repeating: 0, count: 7))
                    let вводВетки = i == 2 ? ОчередьВвода.возврат(код: 36, сдвиг: true)! :
                        i == 3 ? Data([5] + Array(repeating: 0, count: 7) + [42] + Array(repeating: 0, count: 7)) : клавиша
                    guard ветка.подтвердить(конец, принято: конец), ветка.добавить(вводВетки),
                          ветка.передать() == вводВетки, ветка.подтвердить(конец + 2, принято: конец + 2)
                    else { throw Сбой.снимок }
                    ветка = ОчередьВвода()
                    ветка = try ОчередьВвода(диск: копия, единый: true)
                    let новый = i == 4 ? "Иной запрос" : исходный + "A"
                    guard ветка.подтвердить(конец + 2, принято: конец + 2),
                          ветка.отметитьЗапрос(.init(граница: конец + 2, номер: i == 1 ? 1 : 0, текст: новый)),
                          let данные = ветка.входХолста else { throw Сбой.снимок }
                    let следующий = try ModelStepJSON.decodeRequest(данные)
                    let сообщения = следующий.messages
                    guard сообщения.map(\.role) == (i == 0 ? [.system, .user, .assistant, .user] : [.system, .user]),
                          сообщения.last?.content == новый,
                          i != 0 || (сообщения[1].content == исходный && сообщения[2].content == результат.output.content),
                          следующий.invocationID != результат.invocationID,
                          try ветка.история(вызов: следующий.invocationID) == .подготовлен(следующий)
                    else {
                        print("Ошибка контекста", i, сообщения.count)
                        throw Сбой.повтор
                    }
                    if i == 0 {
                        let уточнение = "Второй ответ"
                        let второй = ModelStepResponse(schemaVersion: 1, invocationID: следующий.invocationID,
                            inputSHA256: try ModelStepJSON.inputSHA256(for: следующий), provider: следующий.provider,
                            status: "completed", output: .init(content: уточнение, finishReason: "stop"),
                            metrics: .init(inputBytes: сообщения.reduce(0) { $0 + $1.content.utf8.count },
                                           outputBytes: уточнение.utf8.count))
                        guard ветка.начатьВызов() == следующий, ветка.завершитьВызов(второй),
                              ветка.добавить(клавиша), ветка.передать() == клавиша,
                              ветка.подтвердить(конец + 4, принято: конец + 4) else { throw Сбой.снимок }
                        ветка = ОчередьВвода()
                        ветка = try ОчередьВвода(диск: копия, единый: true)
                        guard ветка.подтвердить(конец + 4, принято: конец + 4),
                              ветка.отметитьЗапрос(.init(граница: конец + 4, номер: 0, текст: новый + "A")),
                              let вход = ветка.входХолста else { throw Сбой.снимок }
                        let третий = try ModelStepJSON.decodeRequest(вход)
                        guard третий.messages == сообщения + [.init(role: .assistant, content: уточнение),
                                                               .init(role: .user, content: новый + "A")],
                              try ветка.история(вызов: следующий.invocationID) == .завершён(следующий, второй),
                              try ветка.история(вызов: третий.invocationID) == .подготовлен(третий)
                        else {
                            print("Ошибка цепочки", третий.messages.count)
                            throw Сбой.повтор
                        }
                        let дискЦепочки = try Data(contentsOf: копия)
                        guard let версия = ветка.версияЖурнала,
                              let конецЗаписи = дискЦепочки.range(of: версия)?.lowerBound,
                              конецЗаписи >= 17, дискЦепочки[конецЗаписи - 17] == 8 else { throw Сбой.снимок }
                        let записано = дискЦепочки.withUnsafeBytes {
                            Int(UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: конецЗаписи - 7, as: UInt32.self)))
                        }
                        print("Размер уточнения", рисунок, вход.count, записано)
                        guard записано < вход.count / 2 else { throw Сбой.повтор }
                        print("Цепочка холста", рисунок, третий.messages.count)
                    }
                }
                print("Контекст восстановлен", рисунок, 5)
            }
            print("Холст гостя после ответа", шаг)
        }
        guard завершено, отправлено == (шаг == 1 ? ввод.count - сохранено : ввод.count - восстановлено) else { throw Сбой.повтор }
    }

    static func проверитьОбрывХоста(_ каталог: URL, _ ресурсы: URL, доРазрешения: Bool, потерятьЗаписей: Int, сохранено: Int = 2, единый: Bool = false, перенос: Bool = false, префиксABC: Int = 3, рисунок: Bool = false) throws {
        let стенд = каталог.appendingPathComponent("хост")
        try FileManager.default.createDirectory(at: стенд, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: стенд) }
        let диск = стенд.appendingPathComponent("live.raw")
        let исходник = каталог.appendingPathComponent("live.raw")
        if единый {
            let основа = try Data(contentsOf: исходник)
            if доРазрешения { try FileManager.default.copyItem(at: исходник, to: диск) }
            let диск = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы)
            do {
                try ДискРедактора.создатьЕдиный(диск, основа: основа)
                throw Сбой.повтор
            } catch POSIXError.EEXIST {}
        } else {
            try FileManager.default.copyItem(at: исходник, to: диск)
        }
        for шаг in 0...2 {
            let единый = единый || (перенос && шаг > 0)
            let сеанс = единый ? стенд.appendingPathComponent(шаг == 0 ? "FUMOS" : "поддержка") : стенд
            if шаг == 2 && единый {
                let новая = стенд.appendingPathComponent("новая-сборка")
                try FileManager.default.createDirectory(at: новая, withIntermediateDirectories: false)
                try Data([42]).write(to: новая.appendingPathComponent("live.raw"))
            }
            let диск = сеанс.appendingPathComponent(единый ? "live.fumdisk" : "live.raw")
            if единый && шаг == 2 && сохранено != 25 && доРазрешения {
                // Последний снимок ABC принадлежит другому ролику, предыдущая копия — текущему.
                let файл = try FileHandle(forUpdating: диск)
                try файл.seek(toOffset: 7 * 512)
                guard var запись = try файл.read(upToCount: 512), запись.count == 512 else { throw Сбой.снимок }
                запись[503] ^= 1
                if сохранено == 2 { запись[471] = 255 }
                запись.resetBytes(in: 20..<24)
                let сумма = запись.withUnsafeBytes { UInt32(crc32(0, $0.bindMemory(to: UInt8.self).baseAddress, 512)) }
                withUnsafeBytes(of: сумма.littleEndian) { запись.replaceSubrange(20..<24, with: $0) }
                try файл.seek(toOffset: 7 * 512)
                try файл.write(contentsOf: запись)
                try файл.synchronize()
                try файл.close()
            }
            if шаг == 2 && префиксABC < 3 {
                // На отдельном остановленном образе моделируем потерю целых пар в хвосте.
                guard единый, сохранено == 0, !доРазрешения, префиксABC >= 0 else { throw Сбой.снимок }
                let файл = try FileHandle(forUpdating: диск)
                try файл.seek(toOffset: UInt64((1 + префиксABC) * 1024))
                try файл.write(contentsOf: Data(count: (3 - префиксABC) * 1024))
                try файл.synchronize()
                try файл.close()
            }
            let процесс = Process()
            процесс.executableURL = Bundle.main.executableURL
            процесс.arguments = ["--хост-vm", стенд.path, ресурсы.path, String(шаг), доРазрешения ? "1" : "0", String(сохранено), единый ? "1" : "0", String(префиксABC), рисунок ? "FUMA1" : "текст"]
            try процесс.run()
            процесс.waitUntilExit()
            let доЗапуска = единый && сохранено == 0 && шаг == 0
            let обрывГруппы = единый && шаг == 1 && сохранено == 0 && !доРазрешения
            let код: Int32 = обрывГруппы ? 74 : доЗапуска ? 73 : (шаг == 0 ? (доРазрешения ? 72 : 71) : 0)
            guard процесс.terminationReason == .exit, процесс.terminationStatus == код
            else { print("Ошибка запуска", шаг, процесс.terminationStatus); throw Сбой.загрузка }
            let данные = try Data(contentsOf: диск, options: .alwaysMapped)
            let ввод = сохранено == 25 ? длинныйВвод : Array("ABC".utf8)
            if единый && шаг == 1 && сохранено == 0 {
                print("Окно восстановило ввод до первой выдачи", ввод.count)
            }
            let число = шаг == 0 ? сохранено : ввод.count
            if сохранено == 25 {
                let начало = шаг == 0 ? 4096 : 7 * 4096
                let раздел = начало + Int(выдачаРедактора[1])
                let страницы = (данные.count - раздел - 4096) / 4096
                if шаг == 0 {
                    guard страницы == 3 else { throw Сбой.снимок }
                } else {
                    let журнал = раздел + 4096
                    guard let конец = stride(from: журнал, through: данные.count - 49, by: 49).first(where: { данные[$0] == 8 })
                    else { throw Сбой.снимок }
                    let длина = данные.withUnsafeBytes { Int(UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: конец + 10, as: UInt32.self))) }
                    // На клавишу пять блоков, ещё по одному на опору и завершение запроса.
                    // Обрыв до разрешения оставляет ещё одно решение и новую пару намерения.
                    if доРазрешения {
                        let повтор = журнал + (2 * число + 1 + 3 * сохранено + 2) * 49
                        guard (0..<3).map({ данные[повтор + 49 * $0] }) == [4, 2, 5] else { throw Сбой.повтор }
                    }
                    let блоков = 5 * число + 2 + (длина + 15) / 16 + (доРазрешения ? 3 : 0)
                    let вызов = конец + 49
                    guard вызов + 49 <= данные.count, данные[вызов] == 10 else { throw Сбой.снимок }
                    var всего = блоков + 1
                    if !доРазрешения {
                        guard let ответ = stride(from: вызов + 49, through: данные.count - 49, by: 49).first(where: { данные[$0] == 11 })
                        else { throw Сбой.снимок }
                        let размер = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(fromByteOffset: ответ + 9, as: UInt64.self)) }
                        guard размер > 0, размер <= ModelStepJSON.maximumEnvelopeBytes else { throw Сбой.снимок }
                        всего += (Int(размер) + 15) / 16 + 1
                        guard ответ + 49 == журнал + всего * 49 else { throw Сбой.снимок }
                    }
                    guard длина > 0, вызов == журнал + блоков * 49,
                          данные.count == журнал + ((всего * 49 + 4095) / 4096) * 4096,
                          данные[(журнал + всего * 49)...].allSatisfy({ $0 == 0 }) else {
                        print("Ошибка размера запроса", длина, страницы, (конец - журнал) / 49)
                        throw Сбой.снимок
                    }
                }
                print("Рост журнала VM", шаг, страницы, число)
            }
            for i in 1..<(число + 1) {
                for j in 0...1 {
                    let p = (2 * i + j) * 512
                    try проверитьЗаголовок(данные, p, j == 0 ? 2 : 1)
                    if !(единый && шаг == 2 && сохранено != 25 && доРазрешения && p == 7 * 512) {
                        let сумма = данные[(p+472)..<(p+504)].map { String(format: "%02x", $0) }.joined()
                        guard сумма == "ee8d62314134bad16c8a7d660171d7ccdad1198ddeb58be5ca781efe6273047e"
                        else { throw Сбой.снимок }
                    }
                    let внеРолика = единый && шаг == 2 && сохранено == 2 && доРазрешения && p == 7 * 512
                    let тактABC = шаг == 2 && префиксABC > 0 && i > префиксABC ? 2 : 1
                    let кадр = единый && сохранено == 0 ? (доРазрешения ? 0 : тактABC)
                        : (сохранено == 25 && доРазрешения ? i / 3 : i) % 12
                    guard данные[p+471] == (внеРолика ? 255 : кадр) else {
                        print("Ошибка кадра снимка", i, j, данные[p+471])
                        throw Сбой.снимок
                    }
                    guard данные[p+24] == i, данные[(p+25)..<(p+25+i)].elementsEqual(ввод.prefix(i))
                    else { throw Сбой.повтор }
                }
            }
            guard данные[((число + 1)*1024)..<((число + 2)*1024)].allSatisfy({ $0 == 0 }),
                  try ОчередьВвода(диск: диск, создать: false, единый: единый).пуста == (шаг != 0 && !обрывГруппы) else { throw Сбой.повтор }
            if единый && шаг == 2 && сохранено == 0 && !доРазрешения {
                print("Группа ABC после FLUSH восстановлена без повтора", префиксABC, "дописано", 3 - префиксABC)
            }
            if единый {
                guard !FileManager.default.fileExists(atPath: диск.appendingPathExtension("input").path)
                else { print("Остался отдельный журнал ввода"); throw Сбой.снимок }
                if доЗапуска {
                    // Полная потеря последнего события внутри уже выделенной страницы.
                    let файл = try FileHandle(forUpdating: диск)
                    let начало = UInt64(данные.count - 4096 + 5 * 49)
                    let конец = начало + 49
                    let запись = Data(данные[Int(начало)..<Int(конец)])
                    guard запись[0] == 1, запись[9] == 67 else { throw Сбой.снимок }
                    let fd = файл.fileDescriptor
                    let ключ = "org.fum-lab.fumos.input-intent-v1"
                    var копия = Data(count: 56)
                    let размер = копия.withUnsafeMutableBytes { fgetxattr(fd, ключ, $0.baseAddress, $0.count, 0, 0) }
                    guard размер == 56 else { throw Сбой.снимок }
                    func отметить(_ блок: Data) throws {
                        let код = блок.withUnsafeBytes { fsetxattr(fd, ключ, $0.baseAddress, $0.count, 0, 0) }
                        guard код == 0 else { throw Сбой.снимок }
                    }
                    func проверитьОтказ() throws {
                        do {
                            _ = try ОчередьВвода(диск: диск, создать: false, единый: true)
                            throw Сбой.снимок
                        } catch CocoaError.fileReadCorruptFile {}
                    }
                    for i in 40..<56 {
                        var порча = копия
                        порча[i] ^= 1
                        try отметить(порча)
                        try проверитьОтказ()
                    }
                    try отметить(копия)
                    if !доРазрешения {
                        guard fremovexattr(fd, ключ, 0) == 0 else { throw Сбой.снимок }
                        try файл.seek(toOffset: начало - 49)
                        guard let резерв = try файл.read(upToCount: 49), резерв.count == 49,
                              резерв[0] == 7, резерв[1..<17] == запись[1..<17] else { throw Сбой.снимок }
                        try файл.seek(toOffset: начало - 49 + 9)
                        try файл.write(contentsOf: Data([68]))
                        try проверитьОтказ()
                        try файл.seek(toOffset: начало - 49)
                        try файл.write(contentsOf: резерв)
                        print("Единый диск, повреждение резерва отклонено, потеря C и атрибута")
                    }
                    try файл.seek(toOffset: начало + 9)
                    try файл.write(contentsOf: Data([68]))
                    try проверитьОтказ()
                    for n in 1..<49 {
                        let часть = запись.prefix(n) + Data(count: 49 - n)
                        try файл.seek(toOffset: начало)
                        try файл.write(contentsOf: часть)
                        let очередь = try ОчередьВвода(диск: диск, создать: false, единый: true)
                        try файл.seek(toOffset: начало)
                        guard !очередь.пуста, try файл.read(upToCount: 49) == часть else { throw Сбой.снимок }
                    }
                    print("Единый диск, 48 обрывов последней клавиши, 17 повреждений отклонены")
                    try файл.seek(toOffset: начало)
                    try файл.write(contentsOf: Data(count: 49))
                    try файл.synchronize()
                    try файл.close()
                    print("Окно потеряло C до запуска VM, следующий процесс восстанавливает ввод")
                    continue
                }
                // Новый inode без расширенных атрибутов и без файлов экспорта.
                var исходный = stat()
                guard lstat(диск.path, &исходный) == 0 else { throw Сбой.снимок }
                if шаг == 0 && сохранено == 25 {
                    // Сжимаем только нулевой резерв на копии. Для продолжения уже не хватит места.
                    let граница = Int(ДискРедактора.разделВвода)
                    guard данные[(7 * 4096)..<граница].allSatisfy({ $0 == 0 }) else { throw Сбой.снимок }
                    let тесный = данные.prefix(7 * 4096) + данные.dropFirst(граница)
                    let проба = стенд.appendingPathComponent("занятый.fumdisk")
                    try тесный.write(to: проба)
                    try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: проба.path)
                    do {
                        let писатель = try ОчередьВвода(диск: проба, единый: true)
                        defer { withExtendedLifetime(писатель) {} }
                        do {
                            _ = try ДискРедактора(проба, единый: true)
                            throw Сбой.повтор
                        } catch let ошибка as POSIXError where ошибка.code.rawValue == EWOULDBLOCK {}
                    }
                    guard try Data(contentsOf: проба) == тесный else { throw Сбой.снимок }
                    var подмена = false
                    do {
                        _ = try ДискРедактора(проба, единый: true) { этап in
                            guard case .подготовка(let адрес) = этап else { return }
                            do {
                                let файл = try FileHandle(forWritingTo: адрес)
                                try файл.write(contentsOf: Data([тесный[0] ^ 1]))
                                try файл.close()
                                подмена = true
                            } catch { return }
                        }
                        print("Ошибка роста — подменённая страница опубликована")
                        throw Сбой.снимок
                    } catch CocoaError.fileReadCorruptFile {}
                    guard подмена, try Data(contentsOf: проба) == тесный else { throw Сбой.снимок }
                    print("Перенос отклонён при подмене страницы копии")
                    var порча = тесный
                    порча[8 * 4096 + 17] ^= 1
                    try порча.write(to: проба)
                    do {
                        _ = try ДискРедактора(проба, единый: true)
                        throw Сбой.снимок
                    } catch CocoaError.fileReadCorruptFile {}
                    guard try Data(contentsOf: проба) == порча else { throw Сбой.снимок }
                    print("Рост отклонён при занятом каталоге и повреждении очереди")
                    try тесный.write(to: диск, options: .atomic)
                } else if шаг == 0 && сохранено == 2 && !доРазрешения {
                    // Гость уже записал B. Теряем обе копии намерения B и атрибут.
                    let хвост = данные.count - 4096
                    guard (0..<12).map({ данные[хвост + 49 * $0] }) == [7, 1, 7, 1, 7, 1, 6, 2, 5, 3, 2, 5],
                          данные[(хвост + 12 * 49)...].allSatisfy({ $0 == 0 })
                    else { throw Сбой.снимок }
                    var потеря = данные
                    потеря.replaceSubrange((хвост + 10 * 49)..<(хвост + 12 * 49), with: Data(count: 98))
                    try потеря.write(to: диск, options: .atomic)
                    print("Единый диск без намерения B после записи гостем")
                } else {
                    try данные.write(to: диск, options: .atomic)
                }
                try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: диск.path)
                var атрибут = stat()
                guard lstat(диск.path, &атрибут) == 0, исходный.st_ino != атрибут.st_ino,
                      getxattr(диск.path, "org.fum-lab.fumos.input-intent-v1", nil, 0, 0, 0) == -1,
                      errno == ENOATTR else { throw Сбой.снимок }
                if шаг == 2 && сохранено == 25 {
                    let обрезка = стенд.appendingPathComponent("короткий.fumdisk")
                    let раздел = 7 * 4096 + Int(выдачаРедактора[1])
                    for длина in [4096, раздел + 4096, данные.count - 1] {
                        try данные.prefix(длина).write(to: обрезка)
                        do {
                            _ = try ДискРедактора(обрезка, единый: true)
                            throw Сбой.снимок
                        } catch CocoaError.fileReadCorruptFile {}
                        guard try Data(contentsOf: обрезка) == данные.prefix(длина) else { throw Сбой.снимок }
                    }
                    let журнал = раздел + 4096
                    let адреса = stride(from: журнал, through: данные.count - 49, by: 49).filter { данные[$0] == 8 }
                    guard адреса.count == 1, let адрес = адреса.first else { throw Сбой.повтор }
                    let куски = stride(from: журнал, to: адрес, by: 49).filter { данные[$0] == 9 }
                    guard let первый = куски.first, первый + куски.count * 49 == адрес else { throw Сбой.снимок }
                    let длина = данные.withUnsafeBytes { Int(UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: адрес + 10, as: UInt32.self))) }
                    let байты = Data(куски.flatMap { данные[($0 + 1)..<($0 + 17)] }.prefix(длина))
                    let запрос = try ModelStepJSON.decodeRequest(байты)
                    guard запрос.messages.first?.content == ИнструкцияХолста.рисунок,
                          запрос.messages.last?.content.utf8.elementsEqual(ввод) == true,
                          try ModelStepJSON.encodeRequest(запрос) == байты else { throw Сбой.снимок }
                    var обрыв = данные
                    обрыв.resetBytes(in: адрес..<(адрес + 49))
                    try обрыв.write(to: обрезка)
                    try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: обрезка.path)
                    do {
                        _ = try ОчередьВвода(диск: обрезка, единый: true)
                        throw Сбой.снимок
                    } catch CocoaError.fileReadCorruptFile {}
                    print("Неполный вход холста отклонён", длина)
                    for позиция in [раздел + 8, журнал + 17, первый + 1, адрес - 1, адрес, адрес + 1, адрес + 9, адрес + 48, данные.count - 1] {
                        var порча = данные
                        порча[позиция] ^= 1
                        try порча.write(to: обрезка)
                        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: обрезка.path)
                        do {
                            _ = try ОчередьВвода(диск: обрезка, единый: true)
                            throw Сбой.снимок
                        } catch CocoaError.fileReadCorruptFile {}
                        guard try Data(contentsOf: обрезка) == порча else { throw Сбой.снимок }
                    }
                    print("Единый диск отклонил три обрезки и три повреждения")
                }
                if шаг == 2 && сохранено == 2 {
                    let события = (0..<257).map { Data(repeating: UInt8(truncatingIfNeeded: $0), count: 16) }
                    do {
                        var одна = try ОчередьВвода(диск: диск, единый: true)
                        do {
                            _ = try ОчередьВвода(диск: диск, единый: true)
                            throw Сбой.повтор
                        } catch let ошибка as POSIXError where ошибка.code.rawValue == EWOULDBLOCK {}
                        var задержки = [UInt64]()
                        guard !одна.добавитьГруппу([события[0], Data()]),
                              !одна.добавитьГруппу([]), одна.пуста else { throw Сбой.повтор }
                        let размер = доРазрешения ? 4 : 1
                        for i in stride(from: 0, to: события.count, by: размер) {
                            let группа = Array(события[i...].prefix(размер))
                            let начало = DispatchTime.now().uptimeNanoseconds
                            guard одна.добавитьГруппу(группа) else { throw Сбой.снимок }
                            задержки.append(DispatchTime.now().uptimeNanoseconds - начало)
                        }
                        // Ввод поступил до первого ответа гостя. Отказ не расходует очередь.
                        guard одна.передатьСтраницу() == nil,
                              !одна.подтвердить(6, принято: 6),
                              одна.передать() == nil,
                              одна.подтвердить(8, принято: 8),
                              !одна.подтвердить(8, принято: 6) else { throw Сбой.повтор }
                        задержки.sort()
                        print("Единый диск, запись группы, нс", размер, задержки.count, "p50", задержки[задержки.count / 2],
                              "p95", задержки[задержки.count * 95 / 100], "max", задержки.last!, "всего", задержки.reduce(0, +))
                    }
                    // На одном из двух прогонов оставляем только содержимое тестового диска.
                    if доРазрешения {
                        guard removexattr(диск.path, "org.fum-lab.fumos.input-intent-v1", 0) == 0
                        else { throw Сбой.снимок }
                    }
                    var снова = try ОчередьВвода(диск: диск, единый: true)
                    guard !снова.подтвердить(10, принято: 10), снова.передать() == nil,
                          снова.подтвердить(8, принято: 8) else {
                        print("Ошибка списания невыданной клавиши")
                        throw Сбой.повтор
                    }
                    var i = 0
                    if доРазрешения {
                        // Подставляем проверенные маски гостя. Между фазами заново открываем журнал.
                        for префикс in 0...4 {
                            let начало = UInt64(8 + 2 * i)
                            guard снова.выдатьГруппу(готово: 4) == Array(события[i..<(i + 4)]),
                                  !снова.подтвердить(начало + 2, принято: начало + 2),
                                  !снова.принятьГруппу(маска: 7) else { throw Сбой.повтор }
                            снова = ОчередьВвода()
                            снова = try ОчередьВвода(диск: диск, создать: false, единый: true)
                            guard !снова.принятьГруппу(маска: 5),
                                  снова.принятьГруппу(маска: (1 << префикс) - 1),
                                  !снова.принятьГруппу(маска: 15) else { throw Сбой.повтор }
                            снова = ОчередьВвода()
                            снова = try ОчередьВвода(диск: диск, создать: false, единый: true)
                            let конец = начало + UInt64(2 * префикс)
                            guard снова.подтвердить(конец, принято: конец) else { throw Сбой.повтор }
                            for j in префикс..<4 {
                                let после = начало + UInt64(2 * (j + 1))
                                guard снова.передать() == события[i + j],
                                      снова.подтвердить(после, принято: после) else { throw Сбой.повтор }
                            }
                            i += 4
                        }
                        print("Группы журнала FUMA проверены", i)
                    }
                    for (i, событие) in события.enumerated().dropFirst(i) {
                        let сектор = UInt64(10 + 2 * i)
                        guard снова.передать() == событие, снова.подтвердить(сектор, принято: сектор)
                        else { throw Сбой.повтор }
                    }
                    guard снова.пуста else { throw Сбой.повтор }
                    print("Единый диск, один писатель, 257 событий на стенде адаптера")
                }
                print("Единый диск", шаг, число)
                continue
            }
            let журнал = try Data(contentsOf: диск.appendingPathExtension("input"))
            if шаг == 0 {
                let подтверждено = сохранено - (доРазрешения ? 0 : 1)
                let типы: [UInt8] = [1,1,1,6] + Array(repeating: [2,5,3], count: подтверждено).flatMap { $0 } + [2,5]
                guard журнал.count == типы.count * 49,
                      типы.indices.allSatisfy({ журнал[$0 * 49] == типы[$0] }) else { throw Сбой.повтор }
                if перенос {
                    let цель = стенд.appendingPathComponent("FUMOS")
                    let результат = try ОчередьВвода.дискОкна(стенд, ресурсы: ресурсы)
                    guard результат.pathExtension == "fumdisk",
                          try FileManager.default.contentsOfDirectory(atPath: цель.path) == ["live.fumdisk"],
                          try Data(contentsOf: результат).prefix(данные.count) == данные,
                          try Data(contentsOf: диск) == данные,
                          try Data(contentsOf: диск.appendingPathExtension("input")) == журнал
                    else { print("Ошибка переноса в единый диск"); throw Сбой.снимок }
                    print("Единый диск из прежнего формата", журнал.count)
                }
                if потерятьЗаписей > 0 {
                    // Потеря хвоста вместе с метаданными ФС на копии стенда.
                    let файл = try FileHandle(forUpdating: диск.appendingPathExtension("input"))
                    guard fremovexattr(файл.fileDescriptor, "org.fum-lab.fumos.input-intent-v1", 0) == 0
                    else { throw Сбой.снимок }
                    try файл.truncate(atOffset: UInt64(журнал.count - 49 * потерятьЗаписей))
                    try файл.synchronize()
                    try файл.close()
                    if потерятьЗаписей == 2 {
                        var очередь = try ОчередьВвода(диск: диск)
                        let начало = UInt64(2 + 2 * подтверждено)
                        guard очередь.передать() == nil,
                              !очередь.подтвердить(начало + 4, принято: начало + 4),
                              !очередь.подтвердить(начало + 2, принято: начало),
                              очередь.передать() == nil,
                              try Data(contentsOf: диск.appendingPathExtension("input")) == журнал.dropLast(98)
                        else { throw Сбой.повтор }
                    }
                    print("Утрачены атрибут и записи перед новым процессом", потерятьЗаписей)
                }
            } else if !журнал.isEmpty { throw Сбой.повтор }
            print("Хост VM", шаг, "сохранено", число, "журнал", журнал.count)
        }
    }

    struct Транспорт: ModelOnlyProcessTransport {
        func run(_ запуск: ModelOnlyProcessSpecification) async -> ModelOnlyProcessOutcome {
            if запуск.arguments == ["--version"] { return .completed(Data("codex-cli 0.177.1\n".utf8)) }
            guard let файл = запуск.standardInputURL, let вход = try? String(contentsOf: файл, encoding: .utf8),
                  вход.contains("Проба холста") else { return .refused }
            let поток = #"""
            {"type":"thread.started","thread_id":"test"}
            {"type":"turn.started"}
            {"type":"item.completed","item":{"id":"1","type":"agent_message","phase":"final_answer","text":"{\"suffix\":\"Готово\"}"}}
            {"type":"turn.completed","usage":{"input_tokens":1,"cached_input_tokens":0,"cache_write_input_tokens":0,"output_tokens":1,"reasoning_output_tokens":0}}
            """#
            return .completed(Data((поток + "\n").utf8))
        }
    }

    nonisolated static func прочитатьМетки(_ блок: Data) -> [UInt64] {
        блок.withUnsafeBytes { байты in
            (0..<7).map { UInt64(littleEndian: байты.loadUnaligned(fromByteOffset: 216 + 8 * $0, as: UInt64.self)) }
        }
    }

    static func проверитьПервыйЗапрос(_ событие: Data) throws {
        for адрес: UInt64 in [2, 5] {
            let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
            defer { try? FileManager.default.removeItem(at: каталог) }
            let диск = каталог.appendingPathComponent("live.fumdisk")
            try ДискРедактора.создатьЕдиный(диск, основа: Data(count: 4096))
            let лист = ПробаVirtIO.ЛистГостя(граница: адрес, номер: 0, текст: "До ввода")
            var очередь = try ОчередьВвода(диск: диск, единый: true)
            let копия = каталог.appendingPathComponent("первый.fumdisk")
            try FileManager.default.copyItem(at: диск, to: копия)
            guard let основа = очередь.версияЖурнала, очередь.подтвердить(адрес, принято: адрес),
                  очередь.отметитьЗапрос(лист), let версия = очередь.версияЖурнала
            else { throw Сбой.повтор }
            let пуск = каталог.appendingPathComponent("пуск.fumdisk")
            let безМетки = каталог.appendingPathComponent("без-метки.fumdisk")
            try FileManager.default.copyItem(at: диск, to: безМетки)
            очередь = ОчередьВвода()
            очередь = try ОчередьВвода(диск: безМетки, создать: false, единый: true)
            guard очередь.подтвердить(адрес, принято: адрес),
                  removexattr(безМетки.path, "org.fum-lab.fumos.input-intent-v1", 0) == 0
            else { throw Сбой.снимок }
            let до = try Data(contentsOf: безМетки)
            guard очередь.начатьВызов() == nil, !очередь.вызовНачат,
                  try Data(contentsOf: безМетки) == до else {
                print("Ошибка запуска после потери отметки", адрес)
                throw Сбой.повтор
            }
            очередь = ОчередьВвода()
            очередь = try ОчередьВвода(диск: диск, создать: false, единый: true)
            guard очередь.подтвердить(адрес, принято: адрес), очередь.версияЖурнала == версия
            else { throw Сбой.повтор }
            print("Запрет запуска без отметки", адрес)
            if адрес == 2 { try FileManager.default.copyItem(at: диск, to: пуск) }
            guard let запрос = очередь.начатьВызов(), let запущен = очередь.версияЖурнала
            else { throw Сбой.повтор }
            очередь = ОчередьВвода()
            let журнал = try Data(contentsOf: диск)
            guard let конец = журнал.range(of: версия)?.upperBound,
                  let начало = журнал.range(of: основа)?.upperBound,
                  конец > начало + 49, журнал[начало] == 9, журнал[конец - 49] == 8
            else { throw Сбой.повтор }
            if адрес == 5 { try FileManager.default.copyItem(at: диск, to: пуск) }
            let записьПуска = Data(журнал[конец..<(конец + 49)])
            guard записьПуска.first == 10 else { throw Сбой.повтор }
            let файлПуска = try FileHandle(forWritingTo: пуск)
            try файлПуска.truncate(atOffset: UInt64(журнал.count))
            for длина in ((адрес == 2 ? 1 : 0)...48).reversed() {
                var часть = Data(записьПуска.prefix(длина))
                часть.count = 49
                try файлПуска.seek(toOffset: UInt64(конец))
                try файлПуска.write(contentsOf: часть)
                guard try ОчередьВвода.история(диск: пуск, вызов: запрос.invocationID) == .исходНеизвестен(запрос),
                      try Data(contentsOf: пуск)[конец..<(конец + 49)] == часть else { throw Сбой.повтор }
                очередь = try ОчередьВвода(диск: пуск, единый: true)
                guard очередь.версияЖурнала == запущен, очередь.начатьВызов() == nil else { throw Сбой.повтор }
                очередь = ОчередьВвода()
            }
            try файлПуска.close()
            очередь = try ОчередьВвода(диск: пуск, единый: true)
            guard очередь.добавить(событие) else { throw Сбой.повтор }
            очередь = ОчередьВвода()
            guard try Data(contentsOf: пуск).starts(with: журнал.prefix(конец + 49)),
                  try ОчередьВвода.история(диск: пуск, вызов: запрос.invocationID) == .исходНеизвестен(запрос)
            else { throw Сбой.повтор }
            print("Первый запрос пережил обрыв запуска", адрес)
            let файл = try FileHandle(forWritingTo: копия)
            try файл.truncate(atOffset: UInt64((конец + 4095) / 4096 + 2) * 4096)
            try файл.seek(toOffset: UInt64(начало))
            try файл.write(contentsOf: журнал[начало..<(конец - 49)])
            for длина in 0..<49 {
                var часть = Data(журнал[(конец - 49)..<(конец - 49 + длина)])
                часть.count = 49
                if часть == журнал[(конец - 49)..<конец] { continue }
                try файл.seek(toOffset: UInt64(конец - 49))
                try файл.write(contentsOf: часть)
                guard try ОчередьВвода.история(диск: копия, вызов: запрос.invocationID) == .отсутствует
                else { throw Сбой.повтор }
            }
            try файл.close()
            let префикс = try Data(contentsOf: копия).prefix(конец)
            очередь = try ОчередьВвода(диск: копия, единый: true)
            guard очередь.версияЖурнала == основа, очередь.начатьВызов() == nil,
                  очередь.подтвердить(адрес, принято: адрес), очередь.добавить(событие)
            else { throw Сбой.повтор }
            очередь = ОчередьВвода()
            guard try Data(contentsOf: копия).starts(with: префикс),
                  try ОчередьВвода.история(диск: копия, вызов: запрос.invocationID) == .отсутствует
            else { throw Сбой.повтор }
            print("Первый запрос без отметки отменён", адрес)
            guard try ОчередьВвода.история(диск: диск, вызов: запрос.invocationID) == .исходНеизвестен(запрос)
            else { throw Сбой.повтор }
            очередь = try ОчередьВвода(диск: диск, создать: false, единый: true)
            guard !очередь.подтвердить(адрес + 2, принято: адрес + 2),
                  очередь.подтвердить(адрес, принято: адрес),
                  очередь.начатьВызов() == nil, !очередь.отметитьЗапрос(лист),
                  очередь.добавить(событие), очередь.передать() == событие,
                  очередь.подтвердить(адрес + 2, принято: адрес + 2) else { throw Сбой.повтор }
            очередь = ОчередьВвода()
            var итог = try ОчередьВвода(диск: диск, создать: false, единый: true)
            guard итог.пуста, итог.подтвердить(адрес + 2, принято: адрес + 2) else { throw Сбой.снимок }
            print("Первый запрос до ввода", адрес, "без повтора")
        }
    }

    private static func проверитьНезавершённоеУточнение(_ диск: URL, _ профиль: ModelProviderIdentity,
                                                       _ событие: Data) throws {
        for режим in 0..<6 {
            let каталог = диск.deletingLastPathComponent().appendingPathComponent("контекст-\(режим)")
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
            let копия = каталог.appendingPathComponent("лист.fumdisk")
            try FileManager.default.copyItem(at: диск, to: копия)
            var ввод = try ОчередьВвода(диск: копия, создать: false, единый: true)
            guard ввод.подтвердить(8, принято: 8), ввод.отметитьЗапрос(.init(граница: 8, номер: 0, текст: "Проба холста!"), провайдер: профиль),
                  let данные = ввод.входХолста, try ModelStepJSON.decodeRequest(данные).messages.count == 4
            else { throw Сбой.проверкаСнимка(строка: #line) }
            if режим != 0 && ввод.начатьВызов() == nil { throw Сбой.повтор }
            if режим != 1 {
                ввод = ОчередьВвода()
                ввод = try ОчередьВвода(диск: копия, создать: false, единый: true)
            }
            let клавиша = режим == 4 ? Data([5] + Array(repeating: 0, count: 15)) : событие
            let текст = "Проба холста!?"
            guard ввод.подтвердить(8, принято: 8), ввод.добавить(клавиша), ввод.передать() == клавиша, ввод.подтвердить(10, принято: 10),
                  ввод.отметитьЗапрос(.init(граница: 10, номер: режим == 3 ? 1 : 0, текст: текст),
                      провайдер: режим == 5 ? CodexCLIContinuation.descriptor : профиль),
                  let следующий = ввод.входХолста else { throw Сбой.повтор }
            let сообщения = try ModelStepJSON.decodeRequest(следующий).messages
            guard сообщения.dropFirst().map(\.content) == (режим < 3 ? ["Проба холста", "Готово", текст] : [текст])
            else { throw Сбой.проверкаСнимка(строка: #line) }
        }
        print("Уточнение после незавершённого запроса — шесть сценариев")
    }

    private static func модельСтенда(_ каталог: URL) -> CodexCLIContinuation {
        let профиль = Data("{}".utf8)
        return CodexCLIContinuation(executable: каталог.appendingPathComponent("нет-cli"), catalog: профиль,
            version: .v0177, expectedCatalogSHA256: SHA256.hash(data: профиль).map { String(format: "%02x", $0) }.joined(),
            transport: Транспорт())
    }

    static func проверитьАдаптер(_ событие: Data) async throws {
        let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: каталог) }
        let отсутствует = каталог.appendingPathComponent("нет-cli")
        let программа = URL(fileURLWithPath: CommandLine.arguments[0]).path
        let ссылка = каталог.appendingPathComponent("cli")
        try FileManager.default.createSymbolicLink(atPath: ссылка.path, withDestinationPath: программа)
        guard CodexCLIContinuation.исполняемыйФайл(ссылка.path),
              !CodexCLIContinuation.исполняемыйФайл(каталог.path),
              !CodexCLIContinuation.исполняемыйФайл("cli") else { throw Сбой.проверкаСнимка(строка: #line) }
        let версия = CodexCLIContinuation.Version.v0177.rawValue
        let неверный = каталог.appendingPathComponent("profile.json")
        try Data("{}".utf8).write(to: неверный)
        for (путь, имя, профиль) in [(программа, версия, неверный), (отсутствует.path, версия, неверный), (программа, версия, отсутствует),
                                     (программа, "?", неверный), (каталог.path, версия, неверный)] {
            guard CodexCLIContinuation.подключить(путь: путь, версия: имя, профиль: профиль) == nil
            else { throw Сбой.проверкаСнимка(строка: #line) }
        }
        let диск = каталог.appendingPathComponent("live.fumdisk")
        var основа = Data(count: 4096)
        основа[0] = 1 // Непустая гостевая страница для поиска границы при росте.
        try ДискРедактора.создатьЕдиный(диск, основа: основа)
        let профиль = Data("{}".utf8)
        let модель = модельСтенда(каталог)
        guard let лист = ОчередьВвода.возврат(код: 36, сдвиг: true),
              let строка = ОчередьВвода.возврат(код: 36, сдвиг: false) else { throw Сбой.повтор }
        for (i, пара) in [([лист, событие], 1), ([строка, событие], 2),
                          ([событие, лист, событие], 2), ([строка, событие, лист, событие], 3),
                          ([лист, лист, событие], 1)].enumerated() {
            let копия = каталог.appendingPathComponent("лист-\(i).fumdisk")
            try FileManager.default.copyItem(at: диск, to: копия)
            var ввод = try ОчередьВвода(диск: копия, единый: true)
            guard ввод.подтвердить(8, принято: 8), ввод.добавитьГруппу(пара.0),
                  let пакет = ввод.передатьСтраницу(группировать: true),
                  Int(пакет[4]) + 1 == пара.1, Int(пакет[2]) + 1 == пара.0.count
            else { throw Сбой.проверкаСнимка(строка: #line) }
        }
        var связь = ПодключениеХолста(модель: nil)
        var проверок = 0
        let время = DispatchTime.now()
        func кадр(_ адрес: UInt64, _ текст: String, _ мс: Int) -> String? {
            связь.принять(.init(граница: адрес, номер: адрес < 6 ? 0 : 1, текст: текст),
                          свободно: true, сейчас: время + .milliseconds(мс)) {
                проверок += 1
                return проверок == 1 ? nil : модель
            }?.текст
        }
        guard кадр(0, "", 0) == nil, проверок == 0,
              кадр(2, "а", 100) == nil, кадр(2, "а", 900) == nil,
              кадр(4, "", 1000) == nil, кадр(4, "", 1100) == nil, проверок == 1,
              кадр(6, "", 1200) == nil, проверок == 2, связь.модель != nil,
              кадр(8, "б", 1300) == nil, кадр(8, "б", 2050) == "б",
              кадр(8, "б", 3000) == nil, проверок == 2 else { throw Сбой.проверкаСнимка(строка: #line) }
        var очередь = try ОчередьВвода(диск: диск, единый: true)
        guard очередь.подтвердить(2, принято: 2), очередь.добавить(событие), очередь.передать() == событие,
              очередь.подтвердить(4, принято: 4),
              очередь.отметитьЗапрос(.init(граница: 4, номер: 0, текст: "Черновик"), провайдер: модель.provider),
              let байты = очередь.входХолста, let черновик = try? ModelStepJSON.decodeRequest(байты),
              очередь.добавить(событие), очередь.передать() == событие,
              очередь.подтвердить(6, принято: 6),
              очередь.отметитьЗапрос(.init(граница: 6, номер: 0, текст: "Проба холста"), провайдер: модель.provider),
              let подготовка = очередь.версияЖурнала,
              очередь.запустить(модель, после: .init(граница: 6, номер: 0, текст: "Проба холста")) == nil,
              очередь.запустить(модель, после: .init(граница: 6, номер: 0, текст: "Проба холста", допускПодготовки: 0)) == nil,
              очередь.версияЖурнала == подготовка else { throw Сбой.повтор }
        let разрешение = ПробаVirtIO.ЛистГостя(граница: 6, номер: 0, текст: "Проба холста", допускПодготовки: 1)
        let папкаДопуска = каталог.appendingPathComponent("допуск")
        try FileManager.default.createDirectory(at: папкаДопуска, withIntermediateDirectories: false)
        let копияДопуска = папкаДопуска.appendingPathComponent("копия.fumdisk")
        try FileManager.default.copyItem(at: диск, to: копияДопуска)
        var повтор = try ОчередьВвода(диск: копияДопуска, создать: false, единый: true)
        let прежний = ПробаVirtIO.ЛистГостя(граница: 6, номер: 0, текст: "Проба холста", допускПодготовки: 31)
        guard повтор.подтвердить(6, принято: 6), повтор.запросДопуска()[1] == 15,
              повтор.разрешилГость(прежний) else { throw Сбой.проверкаСнимка(строка: #line) }
        guard повтор.запустить(модель, после: прежний) == nil,
              повтор.версияЖурнала == подготовка, повтор.учётХолста.запусков == 0
        else { throw Сбой.проверкаСнимка(строка: #line) }
        guard очередь.запустить(модель, после: разрешение) == nil,
              очередь.версияЖурнала == подготовка, очередь.запросДопуска()[1] == 0
        else { throw Сбой.проверкаСнимка(строка: #line) }
        let отказы: [ПробаVirtIO.ЛистГостя] = [
            .init(граница: 6, номер: 0, текст: "Проба холста", допускПодготовки: 0),
            .init(граница: 4, номер: 0, текст: "Проба холста", допускПодготовки: 1),
            .init(граница: 6, номер: 1, текст: "Проба холста", допускПодготовки: 1),
            .init(граница: 6, номер: 0, текст: "Другой текст", допускПодготовки: 1)
        ]
        for отказ in отказы {
            guard очередь.запустить(модель, после: отказ) == nil,
                  очередь.запустить(модель, после: разрешение) == nil,
                  очередь.версияЖурнала == подготовка, очередь.учётХолста.запусков == 0,
                  очередь.запросДопуска()[1] == 0 else { throw Сбой.проверкаСнимка(строка: #line) }
        }
        let чужойКаталог = CodexCLIContinuation(executable: каталог.appendingPathComponent("нет-cli"), catalog: профиль,
            version: .v0177, expectedCatalogSHA256: String(repeating: "0", count: 64), transport: Транспорт())
        guard чужойКаталог.provider == модель.provider, очередь.запустить(чужойКаталог, после: разрешение) == nil,
              очередь.запустить(модель, после: разрешение) == nil, очередь.запросДопуска()[1] == 0,
              очередь.версияЖурнала == подготовка else { throw Сбой.проверкаСнимка(строка: #line) }
        guard let работа = очередь.запустить(модель, после: разрешение), очередь.запустить(модель, после: разрешение) == nil,
              let запуск = очередь.версияЖурнала else { throw Сбой.повтор }
        let обрыв = каталог.appendingPathComponent("обрыв.fumdisk")
        try FileManager.default.copyItem(at: диск, to: обрыв)
        guard очередь.добавить(событие) else { throw Сбой.повтор }
        let ответ = try await работа.value
        let конецОтвета = каталог.appendingPathComponent("конец-ответа.fumdisk")
        try FileManager.default.copyItem(at: диск, to: конецОтвета)
        guard let доОтвета = очередь.версияЖурнала,
              ответ.output.content == "Готово", очередь.завершитьВызов(ответ),
              let послеОтвета = очередь.версияЖурнала,
              очередь.передать() == событие, очередь.подтвердить(8, принято: 8),
              очередь.актуальныйОтвет(для: .init(граница: 6, номер: 0, текст: "Проба холста")) == nil else { throw Сбой.повтор }
        let снимок = try Data(contentsOf: диск)
        guard case .завершён(_, let живой) = try очередь.история(вызов: ответ.invocationID),
              живой == ответ,
              case .исходНеизвестен(let начатый) = try очередь.история(вызов: ответ.invocationID, версия: запуск),
              try очередь.история(вызов: ответ.invocationID, версия: подготовка) == .подготовлен(начатый),
              try Data(contentsOf: диск) == снимок,
              (try? ОчередьВвода.история(диск: диск, вызов: ответ.invocationID)) == nil
        else { throw Сбой.повтор }
        try проверитьНезавершённоеУточнение(диск, модель.provider, событие)
        let повторныйЛист = ПробаVirtIO.ЛистГостя(граница: 8, номер: 0, текст: "Проба холста")
        let обрывЗапроса = каталог.appendingPathComponent("запрос.fumdisk")
        try FileManager.default.copyItem(at: диск, to: обрывЗапроса)
        guard let доЗапроса = очередь.версияЖурнала,
              очередь.отметитьЗапрос(повторныйЛист, провайдер: модель.provider),
              let послеЗапроса = очередь.версияЖурнала,
              let второй = очередь.начатьВызов(), второй.invocationID != ответ.invocationID else { throw Сбой.повтор }
        let учёт = очередь.учётХолста
        guard учёт.запусков == 2, учёт.ответов == 1, учёт.безОтвета == 1,
              учёт.байтовОтветов == UInt64(ответ.output.content.utf8.count) else { throw Сбой.повтор }
        очередь = ОчередьВвода()
        let до = try Data(contentsOf: диск)
        очередь = try ОчередьВвода(диск: диск, создать: false, единый: true)
        guard очередь.учётХолста == учёт, очередь.начатьВызов() == nil,
              очередь.учётХолста == учёт, try Data(contentsOf: диск) == до else { throw Сбой.повтор }
        очередь = ОчередьВвода()
        let история = try ОчередьВвода.история(диск: диск, вызов: ответ.invocationID)
        guard case .завершён(let запрос, let сохранённый) = история,
              сохранённый == ответ, запрос.messages == второй.messages,
              try ОчередьВвода.история(диск: диск, вызов: ответ.invocationID, версия: запуск) == .исходНеизвестен(запрос),
              try ОчередьВвода.история(диск: диск, вызов: ответ.invocationID, версия: подготовка) == .подготовлен(запрос),
              try ОчередьВвода.история(диск: диск, вызов: второй.invocationID, версия: запуск) == .отсутствует,
              (try? ОчередьВвода.история(диск: диск, вызов: "нет", версия: Data(count: 32))) == nil,
              try ОчередьВвода.история(диск: диск, вызов: черновик.invocationID) == .подготовлен(черновик),
              try ОчередьВвода.история(диск: диск, вызов: второй.invocationID) == .исходНеизвестен(второй),
              try ОчередьВвода.история(диск: диск, вызов: "нет") == .отсутствует,
              try Data(contentsOf: диск) == до else { throw Сбой.повтор }
        typealias История = ОчередьВвода.ИсторияВызова
        let состояния: [История] = [.отсутствует, .подготовлен(запрос), .исходНеизвестен(запрос), история]
        let события: [История.Событие] = [.другойВызов, .запрос(запрос), .запуск, .ответ(ответ)]
        for (i, исходное) in состояния.enumerated() {
            for (j, событие) in события.enumerated() {
                var копия = исходное
                do {
                    try копия.принять(событие)
                    guard (j == 0 && копия == исходное) || (j == i + 1 && копия == состояния[j])
                    else { throw Сбой.повтор }
                } catch let ошибка as CocoaError where ошибка.code == .fileReadCorruptFile {
                    guard j != 0, j != i + 1, копия == исходное else { throw Сбой.повтор }
                }
            }
        }
        let компактный = до.prefix(4096) + до.dropFirst(Int(ДискРедактора.разделВвода))
        try компактный.write(to: диск)
        _ = try ДискРедактора(диск, единый: true)
        guard try Data(contentsOf: диск) == до,
              try ОчередьВвода.история(диск: диск, вызов: ответ.invocationID, версия: запуск) == .исходНеизвестен(запрос),
              try ОчередьВвода.история(диск: диск, вызов: ответ.invocationID) == история
        else { throw Сбой.снимок }
        print("Перенос сохранил раннюю и текущую версии вызова")
        // Предыдущий блок перед заголовком запроса содержит только часть конверта.
        guard let место = до.range(of: подготовка)?.lowerBound, место >= 66,
              до[место - 66] == 9, let хвост = до.range(of: запуск)?.upperBound,
              хвост + 1 < до.count else { throw Сбой.повтор }
        guard let начало = до.range(of: доОтвета)?.upperBound,
              let конец = до.range(of: послеОтвета)?.upperBound, конец > начало + 49,
              до[конец - 49] == 11 else { throw Сбой.повтор }
        guard let началоВвода = до.range(of: доЗапроса)?.upperBound,
              let конецВвода = до.range(of: послеЗапроса)?.upperBound,
              конецВвода > началоВвода + 49, до[конецВвода - 49] == 8 else { throw Сбой.повтор }
        let файлЗапроса = try FileHandle(forWritingTo: обрывЗапроса)
        try файлЗапроса.truncate(atOffset: UInt64((конецВвода + 4095) / 4096 * 4096))
        try файлЗапроса.seek(toOffset: UInt64(началоВвода))
        try файлЗапроса.write(contentsOf: до[началоВвода..<(конецВвода - 49)])
        let заголовок = Data(до[(конецВвода - 49)..<конецВвода])
        for длина in 0..<49 {
            var часть = Data(заголовок.prefix(длина))
            часть.count = 49
            if часть == заголовок { continue }
            try файлЗапроса.seek(toOffset: UInt64(конецВвода - 49))
            try файлЗапроса.write(contentsOf: часть)
            guard try ОчередьВвода.история(диск: обрывЗапроса, вызов: второй.invocationID) == .отсутствует,
                  try ОчередьВвода.история(диск: обрывЗапроса, вызов: ответ.invocationID) == история
            else { throw Сбой.повтор }
        }
        try файлЗапроса.close()
        let старыйВвод = try Data(contentsOf: обрывЗапроса).prefix(конецВвода)
        очередь = try ОчередьВвода(диск: обрывЗапроса, единый: true)
        guard очередь.версияЖурнала == доЗапроса, очередь.начатьВызов() == nil,
              очередь.добавить(событие) else { throw Сбой.повтор }
        очередь = ОчередьВвода()
        guard try Data(contentsOf: обрывЗапроса).starts(with: старыйВвод),
              try ОчередьВвода.история(диск: обрывЗапроса, вызов: второй.invocationID) == .отсутствует
        else { throw Сбой.повтор }
        print("Адаптер Codex исключил оборванный запрос после подтверждения клавиши")
        let образОтвета = try FileHandle(forWritingTo: конецОтвета)
        try образОтвета.truncate(atOffset: UInt64((конец + 4095) / 4096 * 4096))
        try образОтвета.seek(toOffset: UInt64(начало))
        try образОтвета.write(contentsOf: до[начало..<(конец - 49)])
        var сохранено = Data()
        for длина in 1..<49 {
            сохранено = Data(до[(конец - 49)..<(конец - 49 + длина)])
            сохранено.count = 49
            if сохранено == до[(конец - 49)..<конец] { continue }
            try образОтвета.seek(toOffset: UInt64(конец - 49))
            try образОтвета.write(contentsOf: сохранено)
            guard try ОчередьВвода.история(диск: конецОтвета, вызов: ответ.invocationID) == .исходНеизвестен(запрос)
            else { throw Сбой.повтор }
        }
        try образОтвета.close()
        let старыеБайты = try Data(contentsOf: конецОтвета).prefix(конец)
        let обрывОтмены = каталог.appendingPathComponent("отмена.fumdisk")
        try FileManager.default.copyItem(at: конецОтвета, to: обрывОтмены)
        очередь = try ОчередьВвода(диск: конецОтвета, единый: true)
        guard очередь.версияЖурнала == доОтвета, очередь.начатьВызов() == nil,
              очередь.добавить(событие) else { throw Сбой.повтор }
        очередь = ОчередьВвода()
        guard try Data(contentsOf: конецОтвета).starts(with: старыеБайты),
              try ОчередьВвода.история(диск: конецОтвета, вызов: ответ.invocationID) == .исходНеизвестен(запрос)
        else { throw Сбой.повтор }
        print("Адаптер Codex отменил оборванное завершение ответа без перезаписи")
        let отмена = Data(try Data(contentsOf: конецОтвета)[конец..<(конец + 49)])
        guard отмена.first == 12 else { throw Сбой.повтор }
        let файлОтмены = try FileHandle(forWritingTo: обрывОтмены)
        try файлОтмены.truncate(atOffset: UInt64((конец + 49 + 4095) / 4096 * 4096))
        for длина in (1...49).reversed() {
            var часть = Data(отмена.prefix(длина))
            часть.count = 49
            try файлОтмены.seek(toOffset: UInt64(конец))
            try файлОтмены.write(contentsOf: часть)
            guard try ОчередьВвода.история(диск: обрывОтмены, вызов: ответ.invocationID) == .исходНеизвестен(запрос),
                  try Data(contentsOf: обрывОтмены)[конец..<(конец + 49)] == часть
            else { throw Сбой.повтор }
            очередь = try ОчередьВвода(диск: обрывОтмены, единый: true)
            guard очередь.версияЖурнала == доОтвета, очередь.начатьВызов() == nil else { throw Сбой.повтор }
            очередь = ОчередьВвода()
        }
        try файлОтмены.close()
        очередь = try ОчередьВвода(диск: обрывОтмены, единый: true)
        guard очередь.добавить(событие) else { throw Сбой.повтор }
        очередь = ОчередьВвода()
        guard try Data(contentsOf: обрывОтмены).starts(with: старыеБайты + отмена),
              try ОчередьВвода.история(диск: обрывОтмены, вызов: ответ.invocationID) == .исходНеизвестен(запрос)
        else { throw Сбой.повтор }
        print("Адаптер Codex проверил 49 границ отмены после обрыва ответа")
        let фрагмент = Data([9]) + Data(repeating: 65, count: 16)
        let запись = фрагмент + Data(SHA256.hash(data: запуск + фрагмент))
        let файлОбрыва = try FileHandle(forWritingTo: обрыв)
        try файлОбрыва.truncate(atOffset: UInt64((хвост + 49 + 4095) / 4096 * 4096))
        try файлОбрыва.seek(toOffset: UInt64(хвост))
        for длина in 1..<49 {
            var остаток = Data(запись.prefix(длина))
            остаток.count = 49
            try файлОбрыва.seek(toOffset: UInt64(хвост))
            try файлОбрыва.write(contentsOf: остаток)
            guard try ОчередьВвода.история(диск: обрыв, вызов: ответ.invocationID) == .исходНеизвестен(запрос),
                  try Data(contentsOf: обрыв)[хвост..<(хвост + 49)] == остаток
            else { throw Сбой.повтор }
        }
        var неверная = запись
        неверная[17] ^= 1
        неверная[18] = 1
        неверная.replaceSubrange(19..<49, with: Data(count: 30))
        try файлОбрыва.seek(toOffset: UInt64(хвост))
        try файлОбрыва.write(contentsOf: неверная)
        do {
            _ = try ОчередьВвода.история(диск: обрыв, вызов: ответ.invocationID)
            throw Сбой.повтор
        } catch let ошибка as CocoaError where ошибка.code == .fileReadCorruptFile {}
        print("Адаптер Codex проверил 48 обрывов фрагмента и подмену суммы")
        try файлОбрыва.seek(toOffset: UInt64(хвост))
        try файлОбрыва.write(contentsOf: запись)
        try файлОбрыва.close()
        let префикс = try Data(contentsOf: обрыв).prefix(хвост + 49)
        // Цепочка корректна, но отметка отмены ссылается на другие фрагменты.
        let ложная = Data([12]) + Data(repeating: 0, count: 16)
        let подмена = ложная + Data(SHA256.hash(data: Data(запись.suffix(32)) + ложная))
        let файлПодмены = try FileHandle(forWritingTo: обрыв)
        try файлПодмены.seek(toOffset: UInt64(префикс.count))
        try файлПодмены.write(contentsOf: подмена)
        try файлПодмены.truncate(atOffset: UInt64((префикс.count + 49 + 4095) / 4096 * 4096))
        try файлПодмены.close()
        do {
            _ = try ОчередьВвода.история(диск: обрыв, вызов: ответ.invocationID)
            throw Сбой.повтор
        } catch let ошибка as CocoaError where ошибка.code == .fileReadCorruptFile {}
        let очистка = try FileHandle(forWritingTo: обрыв)
        try очистка.truncate(atOffset: UInt64(префикс.count))
        let резерв = UInt64((префикс.count + 4095) / 4096 + 17) * 4096
        try очистка.truncate(atOffset: резерв)
        try очистка.seek(toOffset: резерв - 1)
        try очистка.write(contentsOf: Data([1]))
        try очистка.close()
        do {
            _ = try ОчередьВвода.история(диск: обрыв, вызов: ответ.invocationID)
            throw Сбой.повтор
        } catch let ошибка as CocoaError where ошибка.code == .fileReadCorruptFile {}
        let сброс = try FileHandle(forWritingTo: обрыв)
        try сброс.seek(toOffset: резерв - 1)
        try сброс.write(contentsOf: Data([0]))
        try сброс.close()
        guard try ОчередьВвода.история(диск: обрыв, вызов: ответ.invocationID) == .исходНеизвестен(запрос),
              try Data(contentsOf: обрыв).count == Int(резерв) else { throw Сбой.повтор }
        print("Адаптер Codex проверил резерв из 17 дополнительных страниц до последнего байта")
        let недописано = try FileHandle(forWritingTo: обрыв)
        try недописано.seek(toOffset: UInt64(хвост + 25))
        try недописано.write(contentsOf: Data(count: 24))
        try недописано.close()
        очередь = try ОчередьВвода(диск: обрыв, единый: true)
        guard очередь.учётХолста.запусков == 1, очередь.учётХолста.ответов == 0,
              очередь.версияЖурнала == запуск, очередь.начатьВызов() == nil,
              очередь.добавить(событие) else { throw Сбой.повтор }
        очередь = ОчередьВвода()
        guard try Data(contentsOf: обрыв).starts(with: префикс),
              try ОчередьВвода.история(диск: обрыв, вызов: ответ.invocationID) == .исходНеизвестен(запрос)
        else { throw Сбой.повтор }
        print("Адаптер Codex пережил обрыв ответа без повтора и перезаписи")
        let неполная = Data(до[(место - 49)..<(место - 17)])
        do {
            _ = try ОчередьВвода.история(диск: диск, вызов: ответ.invocationID, версия: неполная)
            throw Сбой.повтор
        } catch let ошибка as CocoaError where ошибка.code == .fileReadNoSuchFile {}
        let порча = try FileHandle(forWritingTo: диск)
        try порча.seek(toOffset: UInt64(хвост + 1))
        try порча.write(contentsOf: Data([до[хвост + 1] ^ 1]))
        try порча.close()
        do {
            _ = try ОчередьВвода.история(диск: диск, вызов: ответ.invocationID, версия: подготовка)
            throw Сбой.повтор
        } catch let ошибка as CocoaError where ошибка.code == .fileReadCorruptFile {}
        print("Адаптер Codex отклонил частичную версию и повреждение после среза")
        print("Адаптер Codex проверил 16 переходов истории FUMA")
        print("Адаптер Codex восстановил первый ответ, второй исход неизвестен, диск неизменён")
    }

#if FUMA_DISK_PROFILE
    static func памятьОткрытия(_ диск: URL, вызов: String) throws {
        func память() throws -> mach_task_basic_info_data_t {
            var сведения = mach_task_basic_info_data_t()
            let размер = MemoryLayout<mach_task_basic_info_data_t>.size / MemoryLayout<integer_t>.size
            var длина = mach_msg_type_number_t(размер)
            let код = withUnsafeMutablePointer(to: &сведения) { p in
                p.withMemoryRebound(to: integer_t.self, capacity: размер) {
                    task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &длина)
                }
            }
            guard код == KERN_SUCCESS, длина == размер else { throw Сбой.снимок }
            return сведения
        }
        let до = try память()
        let начало = DispatchTime.now().uptimeNanoseconds
        let очередь = try ОчередьВвода(диск: диск, создать: false, единый: true)
        let время = DispatchTime.now().uptimeNanoseconds - начало
        let после = try память()
        guard очередь.ответХолста?.invocationID == вызов, очередь.пуста else { throw Сбой.повтор }
        print("Память открытия", диск.lastPathComponent, "нс", время, "чтения", очередь.чтенийЖурнала,
              "адреса", до.virtual_size, после.virtual_size, "резидентно", до.resident_size, после.resident_size,
              "пик", после.resident_size_max)
        guard очередь.чтенийЖурнала > 0, очередь.чтенийЖурнала < 100 else { throw Сбой.повтор }
    }

    static func профильЦепочки() throws {
        let вызовы = (0..<32).map { _ in UUID().uuidString.lowercased() }
        func серия(_ полный: Bool) throws -> (Int64, [Data]) {
            let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
            defer { try? FileManager.default.removeItem(at: каталог) }
            let диск = каталог.appendingPathComponent(полный ? "полный.fumdisk" : "ссылки.fumdisk")
            // Начальный лист в секторе 1, как в seed.raw для Apple VM.
            var основа = Data(count: 4096)
            основа[520] = 1
            основа[528] = 1
            try ДискРедактора.создатьЕдиный(диск, основа: основа)
            var очередь = try ОчередьВвода(диск: диск, единый: true)
            var до = stat(), после = stat()
            guard очередь.подтвердить(2, принято: 2), stat(диск.path, &до) == 0 else { throw Сбой.снимок }
            var адрес: UInt64 = 2
            let клавиша = Data([2] + Array(repeating: 0, count: 7) + [65] + Array(repeating: 0, count: 7))
            var пакеты = [Data]()
            let старт = DispatchTime.now().uptimeNanoseconds
            var ожидаемыеБайты: UInt64 = 0
            for (i, вызов) in вызовы.enumerated() {
                очередь.пробаЗапроса = (вызов, полный)
                адрес += 2
                let текст = String(repeating: "A", count: i + 1)
                guard очередь.добавить(клавиша), очередь.передать() == клавиша,
                      очередь.подтвердить(адрес, принято: адрес),
                      очередь.отметитьЗапрос(.init(граница: адрес, номер: 0, текст: текст)),
                      let вход = очередь.входХолста, let запрос = очередь.начатьВызов(),
                      запрос.invocationID == вызов, запрос.messages.count == 2 * (i + 1)
                else { throw Сбой.снимок }
                let результат = "Ответ \(i) " + String(repeating: "Б", count: 128)
                let ответ = ModelStepResponse(schemaVersion: 1, invocationID: вызов,
                    inputSHA256: try ModelStepJSON.inputSHA256(for: запрос), provider: запрос.provider,
                    status: "completed", output: .init(content: результат, finishReason: "stop"),
                    metrics: .init(inputBytes: запрос.messages.reduce(0) { $0 + $1.content.utf8.count },
                                   outputBytes: результат.utf8.count))
                guard очередь.завершитьВызов(ответ) else { throw Сбой.повтор }
                ожидаемыеБайты += UInt64(результат.utf8.count)
                пакеты.append(вход)
            }
            let последний = очередь.ответХолста
            очередь = ОчередьВвода()
            let записано = DispatchTime.now().uptimeNanoseconds
            guard stat(диск.path, &после) == 0 else { throw Сбой.снимок }
            let процесс = Process()
            процесс.executableURL = Bundle.main.executableURL
            процесс.arguments = ["--память-открытия", диск.path, вызовы[вызовы.count - 1]]
            try процесс.run()
            процесс.waitUntilExit()
            guard процесс.terminationReason == .exit, процесс.terminationStatus == 0 else { throw Сбой.повтор }
            let чтение = DispatchTime.now().uptimeNanoseconds
            очередь = try ОчередьВвода(диск: диск, создать: false, единый: true)
            let открытие = DispatchTime.now().uptimeNanoseconds - чтение
            guard очередь.подтвердить(адрес, принято: адрес), очередь.входХолста == пакеты.last,
                  последний != nil, очередь.ответХолста == последний, очередь.начатьВызов() == nil
            else { throw Сбой.повтор }
            let прирост = после.st_size - до.st_size
            print("Профиль цепочки", полный ? "полный" : "ссылки", пакеты.count,
                  "рост", прирост, "выделено", (после.st_blocks - до.st_blocks) * 512,
                  "запись нс", записано - старт, "открытие нс", открытие)
            очередь = ОчередьВвода()
            // Прогрев одновременно отделяет рост образа от повторных открытий.
            _ = try ДискРедактора(диск, единый: true)
            func подключение(_ вместе: Bool) throws -> UInt64 {
                let начало = DispatchTime.now().uptimeNanoseconds
                let носитель: ДискРедактора
                let ввод: ОчередьВвода
                if вместе {
                    (носитель, ввод) = try ДискРедактора.подключитьОкно(диск)
                } else {
                    try ОчередьВвода.восстановитьЗеркало(диск)
                    носитель = try ДискРедактора(диск, единый: true)
                    ввод = try ОчередьВвода(диск: диск, создать: false, единый: true)
                }
                defer { withExtendedLifetime(носитель) {} }
                let время = DispatchTime.now().uptimeNanoseconds - начало
                guard ввод.учётХолста.запусков == 32, ввод.учётХолста.безОтвета == 0,
                      ввод.учётХолста.байтовОтветов == ожидаемыеБайты,
                      ввод.пуста, ввод.ответХолста == последний, ввод.входХолста == пакеты.last
                else { throw Сбой.повтор }
                return время
            }
            var отдельно = [UInt64](), вместе = [UInt64]()
            for i in 0..<5 {
                if i.isMultiple(of: 2) { отдельно.append(try подключение(false)) }
                вместе.append(try подключение(true))
                if !i.isMultiple(of: 2) { отдельно.append(try подключение(false)) }
            }
            print("Подключение окна", полный, "медиана нс отдельно", отдельно.sorted()[2], "вместе", вместе.sorted()[2])
            return (прирост, пакеты)
        }
        let сначалаСсылки = ProcessInfo.processInfo.environment["FUMA_PROFILE_LINKS_FIRST"] == "1"
        let первая = try серия(!сначалаСсылки)
        let вторая = try серия(сначалаСсылки)
        let (полный, ссылки) = сначалаСсылки ? (вторая, первая) : (первая, вторая)
        guard полный.1 == ссылки.1, ссылки.0 < полный.0 else { throw Сбой.повтор }
    }
#endif

    // 72-й знак переносится на новую строку. После Backspace каретка на правом краю.
    static func проверитьКрай(_ каталог: URL, _ ресурсы: URL) async throws {
        let диск = каталог.appendingPathComponent("край.fumdisk")
        try ДискРедактора.создатьЕдиный(диск, основа: Data(contentsOf: ресурсы.appendingPathComponent("Resources/seed.raw")))
        let носитель = try ДискРедактора(диск, единый: true)
        var очередь = try ОчередьВвода(диск: диск, единый: true)
        let настройки = конфигурация(ресурсы, носитель)
        let имя = каталог.appendingPathComponent("край").path
        var шаг = 0
        let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                           имя + ".mp4", имя + ".raw"]) { @Sendable _, _, маска, сектор, заголовок, лист, _ in
            DispatchQueue.main.sync {
                guard очередь.подтвердитьГостя(сектор, заголовок: заголовок), очередь.пуста,
                      лист.текст == String(repeating: "X", count: шаг == 73 ? 71 : шаг) else { return nil }
                defer { шаг += 1 }
                if шаг == 71 || шаг == 73 {
                    guard маска.count == 384000, (40..<80).allSatisfy({ y in
                        маска[y * 1600 + 1595] == 255 && маска[y * 1600 + 1596] == 255
                    }) else { return nil }
                }
                if шаг == 73 { return Data(count: 512) }
                var запись = Data(count: 16)
                запись[0] = шаг == 72 ? 5 : 2
                запись[8] = шаг == 72 ? 42 : 88
                guard очередь.добавить(запись) else { return nil }
                return очередь.передатьСтраницу()
            }
        }
        defer { withExtendedLifetime((устройство, носитель)) {} }
        настройки.customVirtioDevices = [устройство.подключить()]
        try await дождатьсяОстановки(настройки)
        guard шаг == 74 else { throw Сбой.повтор }
        print("Проверены 72 знака, Backspace и оба столбца каретки у края")
    }

    static func проверить() async throws {
        if CommandLine.arguments.count == 4 && CommandLine.arguments[1] == "--край-vm" {
            try await проверитьКрай(URL(fileURLWithPath: CommandLine.arguments[2]), URL(fileURLWithPath: CommandLine.arguments[3]))
            return
        }
        #if FUMA_APP_CYCLE
        if CommandLine.arguments.count == 4 && CommandLine.arguments[1] == "--замер-цикла" {
            if ProcessInfo.processInfo.environment["FUMA_PREVIEW"] == "1" {
                try await проверитьОтменуКадра()
                var образец = Data(count: 384000)
                образец[0] = 255
                образец[1] = 255
                try await проверитьMetal(образец, масштаб: 20, проба: true)
            }
            let база = URL(fileURLWithPath: CommandLine.arguments[2])
            let ресурсы = URL(fileURLWithPath: CommandLine.arguments[3])
            if ProcessInfo.processInfo.environment["FUMA_WRITE_ERROR_PROBE"] == "1" {
                for опыт in ОтказДиска.allCases { try await проверитьОтказЗаписи(база, ресурсы, опыт) }
            }
            let цикл = база.appendingPathComponent("цикл")
            func ввод(_ имя: String, совместно: Bool) async throws -> Data {
                let путь = база.appendingPathComponent(имя)
                try FileManager.default.createDirectory(at: путь, withIntermediateDirectories: false)
                try FileManager.default.copyItem(at: ресурсы.appendingPathComponent("Resources/seed.raw"),
                                                 to: путь.appendingPathComponent("live.raw"))
                print("Ввод VirtIO", имя)
                return try await проверитьТактГрупп(путь, ресурсы, группировать: true, поОдной: true,
                                                    параллельно: совместно ? цикл : nil)
            }
            let отдельно = try await ввод("отдельно", совместно: false)
            async let шаг: Void = ЦиклВыпуска.шаг(каталог: цикл)
            let вместе = try await ввод("совместно", совместно: true)
            try await шаг
            guard отдельно == вместе else { throw Сбой.повтор }
            print("Совпали байты ввода", вместе.count)
            return
        }
        #endif
        if CommandLine.arguments.count == 5, CommandLine.arguments[1] == "--лист-vm" {
            let этап = CommandLine.arguments[4]
            guard обрывыЛиста.contains(этап) || ["открытие", "принять", "сверка"].contains(этап) else { throw Сбой.загрузка }
            try await тактСменыЛиста(URL(fileURLWithPath: CommandLine.arguments[2]),
                                    URL(fileURLWithPath: CommandLine.arguments[3]), этап)
            return
        }
        if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--смена-листа" {
            try await проверитьСменуЛиста(URL(fileURLWithPath: CommandLine.arguments[2]))
            return
        }
        if CommandLine.arguments.count == 6, CommandLine.arguments[1] == "--группы-vm" {
            let каталог = URL(fileURLWithPath: CommandLine.arguments[2])
            let ресурсы = URL(fileURLWithPath: CommandLine.arguments[3])
            let имя = CommandLine.arguments[4]
            guard ["такт-одиночный", "такт-групп", "такт-обрыв"].contains(имя) else { throw Сбой.загрузка }
            switch CommandLine.arguments[5] {
            case "запись":
                _ = try await проверитьТактГрупп(каталог, ресурсы, группировать: имя != "такт-одиночный", обрыв: имя == "такт-обрыв")
            case let действие:
                let потеря = (0..<8).first { действие == "сектор-\($0)" }
                let префикс = (0..<4).first { действие == "префикс-\($0)" }
                guard действие == "продолжение" || (имя == "такт-обрыв" && (потеря != nil || префикс != nil))
                else { throw Сбой.загрузка }
                let длина = префикс ?? 4
                let суффикс = потеря.map { "-сектор-\($0)" } ?? префикс.map { "-\($0)" } ?? ""
                let стенд = каталог.appendingPathComponent(имя + "-холодный" + суффикс)
                let фс = FileManager.default
                try фс.createDirectory(at: стенд, withIntermediateDirectories: false)
                try фс.copyItem(at: каталог.appendingPathComponent(имя).appendingPathComponent("группы.fumdisk"),
                                to: стенд.appendingPathComponent("группы.fumdisk"))
                guard try фс.contentsOfDirectory(atPath: стенд.path) == ["группы.fumdisk"] else { throw Сбой.снимок }
                if let потеря {
                    let диск = стенд.appendingPathComponent("группы.fumdisk")
                    let файл = try FileHandle(forWritingTo: диск)
                    let пара = потеря / 2
                    try файл.seek(toOffset: UInt64(504 + потеря) * 512)
                    try файл.write(contentsOf: Data(count: 512))
                    try файл.seek(toOffset: UInt64(253 + пара) * 1024)
                    try файл.write(contentsOf: Data(count: (3 - пара) * 1024))
                    try файл.synchronize()
                    try файл.close()
                    let до = try Data(contentsOf: диск)
                    let начало = (504 + (потеря ^ 1)) * 512
                    guard !до[начало..<(начало + 512)].allSatisfy({ $0 == 0 }) else { throw Сбой.снимок }
                    do {
                        _ = try ОчередьВвода(диск: диск, создать: false, единый: true)
                        throw Сбой.повтор
                    } catch CocoaError.fileReadCorruptFile {}
                    guard try Data(contentsOf: диск) == до else { throw Сбой.снимок }
                    let p = (504 + потеря) * 512
                    // Ненулевая цель и повреждённый источник требуют отказа без записи.
                    for адрес in [p + 25, начало + 20] {
                        let проба = стенд.appendingPathComponent("порча-\(адрес).fumdisk")
                        try фс.copyItem(at: диск, to: проба)
                        let порча = try FileHandle(forWritingTo: проба)
                        try порча.seek(toOffset: UInt64(адрес))
                        try порча.write(contentsOf: Data([до[адрес] ^ 1]))
                        try порча.close()
                        let снимок = try Data(contentsOf: проба)
                        do {
                            try ОчередьВвода.восстановитьЗеркало(проба)
                            throw Сбой.повтор
                        } catch CocoaError.fileReadCorruptFile {}
                        guard try Data(contentsOf: проба) == снимок else { throw Сбой.снимок }
                    }
                    _ = try ДискРедактора.подключитьОкно(диск)
                    let после = try Data(contentsOf: диск)
                    let эталон = try Data(contentsOf: каталог.appendingPathComponent(имя).appendingPathComponent("группы.fumdisk"), options: .alwaysMapped)
                    guard до.prefix(p) == после.prefix(p), до.dropFirst(p + 512) == после.dropFirst(p + 512),
                          после[p..<(p + 512)] == эталон[p..<(p + 512)] else { throw Сбой.снимок }
                    try ОчередьВвода.восстановитьЗеркало(диск)
                    guard try Data(contentsOf: диск) == после else { throw Сбой.снимок }
                    try await продолжитьПослеГрупп(стенд, ресурсы, сохранено: 252 + пара)
                    print("Восстановлен сектор", 504 + потеря)
                    return
                }
                let сохранено = имя == "такт-обрыв" ? 251 + длина : 257
                if длина < 4 {
                    let файл = try FileHandle(forWritingTo: стенд.appendingPathComponent("группы.fumdisk"))
                    try файл.seek(toOffset: UInt64(сохранено + 1) * 1024)
                    try файл.write(contentsOf: Data(count: (4 - длина) * 1024))
                    try файл.synchronize()
                    try файл.close()
                }
                try await продолжитьПослеГрупп(стенд, ресурсы, сохранено: сохранено)
            }
            return
        }
#if FUMA_DISK_PROFILE
        if CommandLine.arguments.count == 4, CommandLine.arguments[1] == "--память-открытия" {
            try памятьОткрытия(URL(fileURLWithPath: CommandLine.arguments[2]), вызов: CommandLine.arguments[3])
            return
        }
        if CommandLine.arguments.dropFirst().elementsEqual(["--профиль-цепочки"]) {
            try профильЦепочки()
            return
        }
#endif
        if CommandLine.arguments.count == 4 && CommandLine.arguments[1] == "--обрыв-замены" {
            let путь = URL(fileURLWithPath: CommandLine.arguments[2])
            _ = try ДискРедактора(путь, единый: true) { этап in
                switch (этап, CommandLine.arguments[3]) {
                case (.подготовка(let копия), "подготовка"):
                    FileHandle.standardOutput.write(Data(копия.path.utf8))
                    _exit(76)
                case (.до, "до"): _exit(74)
                case (.после, "после"): _exit(75)
                default: break
                }
            }
            throw Сбой.снимок
        }
        if CommandLine.arguments.count == 10 && CommandLine.arguments[1] == "--хост-vm" {
            try await запуститьХост()
            return
        }
        let образец = Data([2] + Array(repeating: 0, count: 7) + [65] + Array(repeating: 0, count: 7))
        if CommandLine.arguments.dropFirst().elementsEqual(["--проверка-адаптера"]) {
            try await проверитьАдаптер(образец)
            return
        }
        if CommandLine.arguments.count == 3 && CommandLine.arguments[1] == "--обрыв-ввода" {
            var очередь = try ОчередьВвода(диск: URL(fileURLWithPath: CommandLine.arguments[2]))
            guard очередь.подтвердить(2, принято: 2), очередь.добавить(образец),
                  очередь.передать() == образец, очередь.добавить(образец) else { throw Сбой.повтор }
            _exit(70)
        }
        for ошибка in ["[]", "[[]]", "[[[0,0,0],[3]]]", "[[[0,0,0],[1,721,0],[3]]]",
                       "[[[0,0,0],[2,0,481,4,4],[3]]]", "[[[0,0,0],[1,4,4]]]",
                       "[[[0,0,0],[1,1,1],[3],[3]]]", "[[[1,0,0],[1,4,4],[3]]]"] {
            guard ОчередьВвода.командыРисунка("FUMA1 " + ошибка) == nil else { throw Сбой.повтор }
        }
        let инструкция = ModelMessage(role: .system, content: "Инструкция")
        let текущий = ModelMessage(role: .user, content: "Последнее уточнение")
        var пары = [ModelMessage]()
        for i in 0..<64 {
            пары.append(.init(role: .user, content: "Вопрос \(i)"))
            пары.append(.init(role: .assistant, content: "Ответ \(i)"))
        }
        for пропустить in [1, 2, 64] {
            var история = пары
            if пропустить > 1 {
                история[2 * пропустить - 1] = .init(role: .assistant,
                    content: String(repeating: "я", count: ModelStepJSON.maximumEnvelopeBytes / 2))
            }
            guard let данные = ОчередьВвода.упаковатьУточнение([инструкция] + история + [текущий],
                                                              провайдер: CodexCLIContinuation.descriptor),
                  try ModelStepJSON.decodeRequest(данные).messages ==
                    [инструкция] + Array(история.dropFirst(2 * пропустить)) + [текущий]
            else { throw Сбой.повтор }
            print("Пропущено пар", пропустить)
        }
        let основаЗапроса = Data(repeating: 65, count: 160)
        var образецЗапроса = основаЗапроса
        образецЗапроса[0] = 66
        образецЗапроса[159] = 67
        let ссылка = ОчередьВвода.сжатьЗапрос(образецЗапроса, после: основаЗапроса)
        guard ссылка.count == 45,
              try ОчередьВвода.раскрытьЗапрос(ссылка, после: основаЗапроса) == образецЗапроса,
              try ОчередьВвода.раскрытьЗапрос(образецЗапроса, после: nil) == образецЗапроса,
              (try? ОчередьВвода.раскрытьЗапрос(ссылка, после: nil)) == nil,
              (try? ОчередьВвода.раскрытьЗапрос(ссылка, после: Data(count: 160))) == nil
        else { throw Сбой.снимок }
        for i in 1..<ссылка.count {
            var порча = ссылка
            порча[i] ^= 0xff
            guard (try? ОчередьВвода.раскрытьЗапрос(порча, после: основаЗапроса)) == nil,
                  (try? ОчередьВвода.раскрытьЗапрос(Data(ссылка.prefix(i)), после: основаЗапроса)) == nil
            else { throw Сбой.снимок }
        }
        print("Проверены обрывы ссылки", ссылка.count - 1)
#if FUMA_DISK_PROFILE
        if ProcessInfo.processInfo.environment["FUMA_PROFILE_REPLAY"] == "1" { try профильЦепочки() }
#endif
        try проверитьПервыйЗапрос(образец)
        try await проверитьАдаптер(образец)
        var поток = ОчередьВвода()
        guard поток.подтвердить(2, принято: 2) else { throw Сбой.снимок }
        for i in 0..<1024 {
            поток.добавить(Data(repeating: UInt8(truncatingIfNeeded: i), count: 16))
        }
        for i in 0..<1024 {
            guard поток.передать() == Data(repeating: UInt8(truncatingIfNeeded: i), count: 16),
                  !поток.пуста, поток.подтвердить(UInt64(4 + 2 * i), принято: UInt64(4 + 2 * i)) else { throw Сбой.повтор }
        }
        guard поток.пуста else { throw Сбой.повтор }
        var проба = ОчередьВвода()
        let событие = Data(repeating: 2, count: 16)
        проба.добавить(событие)
        guard !проба.подтвердить(0, принято: 0), проба.передать() == nil,
              проба.подтвердить(2, принято: 2), проба.передать() == событие,
              !проба.подтвердить(2, принято: 2), !проба.подтвердить(6, принято: 6),
              !проба.подтвердить(4, принято: 2), !проба.подтвердить(4, принято: 5),
              !проба.пуста, проба.передать() == nil,
              проба.подтвердить(4, принято: 4), проба.пуста, проба.подтвердить(4, принято: 4)
        else { throw Сбой.повтор }
        var такт = ТактВидео()
        let t = DispatchTime(uptimeNanoseconds: 1_000_000_000)
        let срок = такт.ожидание(ввод: false, сейчас: t)
        let быстро = t + .milliseconds(5)
        var пакетВвода = Data(count: 512)
        пакетВвода[0] = 1
        guard (1_083_333_000...1_083_334_000).contains(срок.uptimeNanoseconds),
              такт.ожидание(ввод: true, сейчас: быстро) == быстро,
              такт.ответ(пакетВвода, завершение: false, сейчас: быстро)[3] == 1,
              такт.ожидание(ввод: false, сейчас: быстро) == срок,
              такт.ответ(пакетВвода, завершение: false, сейчас: срок) == пакетВвода,
              такт.ожидание(ввод: false, сейчас: срок) > срок,
              такт.ответ(nil, завершение: true, сейчас: срок)[0] == 0 else { throw Сбой.повтор }
        print("Проверен такт видео при вводе до границы и на границе")
        let каталог = URL(fileURLWithPath: CommandLine.arguments[1])
        let ресурсы = URL(fileURLWithPath: CommandLine.arguments[2])
        var диск = каталог.appendingPathComponent("live.raw")
        try проверитьОбрывХоста(каталог, ресурсы, доРазрешения: false, потерятьЗаписей: 0, сохранено: 25, единый: true, рисунок: true)
        try await проверитьОтказОкна(каталог, ресурсы)
        try await проверитьСменуЛиста(ресурсы)
        let одиночные = try отдельныйХостГрупп(каталог, ресурсы, группировать: false)
        let групповые = try отдельныйХостГрупп(каталог, ресурсы, группировать: true)
        guard одиночные == групповые else {
            print("Ошибка совпадения пар VirtIO", zip(одиночные, групповые).prefix(while: { $0 == $1 }).count)
            throw Сбой.повтор
        }

        let послеОбрываГруппы = try отдельныйХостГрупп(каталог, ресурсы, группировать: true, обрыв: true)
        guard послеОбрываГруппы == одиночные else { throw Сбой.повтор }
        print("Обрыв до подтверждения группы, совпало байтов", послеОбрываГруппы.count)
        for режим in [true, false] {
            let поОдной = try await проверитьТактГрупп(каталог, ресурсы, группировать: режим, поОдной: true)
            guard поОдной == одиночные.prefix(257 * 1024) else { throw Сбой.повтор }
        }
        print("Совпадение пар VirtIO", групповые.count)
        for префикс in 0..<3 {
            try проверитьОбрывХоста(каталог, ресурсы, доРазрешения: false,
                                    потерятьЗаписей: 0, сохранено: 0, единый: true, префиксABC: префикс)
        }
        for доРазрешения in [false, true] {
            try проверитьОбрывХоста(каталог, ресурсы, доРазрешения: доРазрешения,
                                    потерятьЗаписей: 0, сохранено: 0, единый: true)
            try проверитьОбрывХоста(каталог, ресурсы, доРазрешения: доРазрешения,
                                    потерятьЗаписей: 0, перенос: true)
            try проверитьОбрывХоста(каталог, ресурсы, доРазрешения: доРазрешения,
                                    потерятьЗаписей: 0, сохранено: 25, единый: true)
            try проверитьОбрывХоста(каталог, ресурсы, доРазрешения: доРазрешения,
                                    потерятьЗаписей: 0, единый: true)
            try проверитьОбрывХоста(каталог, ресурсы, доРазрешения: доРазрешения,
                                    потерятьЗаписей: 2, сохранено: доРазрешения ? 0 : 1)
            for потерятьЗаписей in 0...2 {
                try проверитьОбрывХоста(каталог, ресурсы, доРазрешения: доРазрешения, потерятьЗаписей: потерятьЗаписей)
            }
        }
        let потеря = каталог.appendingPathComponent("потеря.raw")
        try Data().write(to: потеря, options: .withoutOverwriting)
        let журналПотери = потеря.appendingPathExtension("input")
        do {
            var очередь = try ОчередьВвода(диск: потеря)
            guard очередь.подтвердить(2, принято: 2), очередь.добавить(образец),
                  очередь.передать() == образец else { throw Сбой.повтор }
        }
        let прежнийЖурнал = try Data(contentsOf: журналПотери)
        do {
            var очередь = try ОчередьВвода(диск: потеря)
            guard очередь.подтвердить(4, принято: 4), очередь.пуста, очередь.добавить(образец),
                  очередь.передать() == образец else { throw Сбой.повтор }
        }
        let целый = try Data(contentsOf: журналПотери)
        guard целый.count == 196 else { throw Сбой.снимок }
        guard прежнийЖурнал.count == целый.count, прежнийЖурнал != целый else { throw Сбой.повтор }
        for i in 0...49 {
            var вариант = целый
            if i == 49 { вариант = прежнийЖурнал } else { вариант[i] ^= 1 }
            let файл = try FileHandle(forUpdating: журналПотери)
            try файл.write(contentsOf: вариант)
            try файл.close()
            do {
                _ = try ОчередьВвода(диск: потеря)
                throw Сбой.повтор
            } catch CocoaError.fileReadCorruptFile {}
            guard try Data(contentsOf: журналПотери) == вариант else { throw Сбой.снимок }
        }
        let вернуть = try FileHandle(forUpdating: журналПотери)
        try вернуть.write(contentsOf: целый)
        try вернуть.close()
        guard !(try ОчередьВвода(диск: потеря)).пуста else { throw Сбой.повтор }
        print("Отклонены 49 повреждений клавиши и прежний журнал той же длины")
        for длина in [147, 98, 49, 0] {
            let файл = try FileHandle(forUpdating: журналПотери)
            try файл.truncate(atOffset: UInt64(длина))
            try файл.close()
            do {
                var очередь = try ОчередьВвода(диск: потеря)
                if очередь.подтвердить(6, принято: 6), очередь.передать() == образец {
                    print("Ошибка повторной отправки после потери намерения")
                }
                throw Сбой.повтор
            } catch CocoaError.fileReadCorruptFile {}
            guard try Data(contentsOf: журналПотери) == целый.prefix(длина) else { throw Сбой.снимок }
        }
        print("Потеря целых блоков обнаружена без повтора")
        let стенд = каталог.appendingPathComponent("очередь.raw")
        try Data().write(to: стенд, options: .withoutOverwriting)
        let ребёнок = Process()
        ребёнок.executableURL = Bundle.main.executableURL
        ребёнок.arguments = ["--обрыв-ввода", стенд.path]
        try ребёнок.run()
        ребёнок.waitUntilExit()
        guard ребёнок.terminationStatus == 70 else { throw Сбой.повтор }
        do {
            var восстановлено = try ОчередьВвода(диск: стенд)
            guard !восстановлено.подтвердить(4, принято: 2),
                  восстановлено.подтвердить(2, принято: 2), восстановлено.передать() == образец,
                  восстановлено.подтвердить(4, принято: 4), восстановлено.передать() == образец,
                  восстановлено.подтвердить(6, принято: 6), восстановлено.пуста else { throw Сбой.повтор }
        }
        guard try ОчередьВвода(диск: стенд).пуста else { throw Сбой.повтор }
        let хвост = стенд.appendingPathExtension("input")
        do {
            var первая = try ОчередьВвода(диск: стенд)
            guard первая.добавить(образец) else { throw Сбой.снимок }
            do {
                _ = try ОчередьВвода(диск: стенд)
                throw Сбой.повтор
            } catch let ошибка as POSIXError where ошибка.code.rawValue == EWOULDBLOCK {}
            withExtendedLifetime(первая) {}
        }
        let запись = try Data(contentsOf: хвост)
        var порча = запись
        порча[8] ^= 1
        for вариант in [порча, Data(запись.dropLast())] {
            try вариант.write(to: хвост)
            do {
                _ = try ОчередьВвода(диск: стенд)
                throw Сбой.повтор
            } catch CocoaError.fileReadCorruptFile {}
            guard try Data(contentsOf: хвост) == вариант else { throw Сбой.снимок }
        }
        // Обрыв подтверждения после первой из двух разных клавиш.
        try Data().write(to: хвост)
        let вторая = Data([2] + Array(repeating: 0, count: 7) + [66] + Array(repeating: 0, count: 7))
        do {
            var очередь = try ОчередьВвода(диск: стенд)
            guard очередь.подтвердить(2, принято: 2), очередь.добавить(образец),
                  очередь.передать() == образец, очередь.добавить(вторая),
                  очередь.подтвердить(4, принято: 4) else { throw Сбой.повтор }
        }
        let полная = try Data(contentsOf: хвост)
        guard полная.count == 6 * 49 else { throw Сбой.снимок }
        for длина in 1..<49 {
            let часть = Data(полная.prefix(5 * 49 + длина))
            try часть.write(to: хвост)
            do {
                var очередь = try ОчередьВвода(диск: стенд)
                guard !очередь.подтвердить(2, принято: 2), очередь.передать() == nil,
                      try Data(contentsOf: хвост) == часть,
                      очередь.подтвердить(4, принято: 4),
                      try Data(contentsOf: хвост) == полная else { throw Сбой.повтор }
            }
            var снова = try ОчередьВвода(диск: стенд)
            guard снова.подтвердить(4, принято: 4), снова.передать() == вторая,
                  снова.подтвердить(6, принято: 6), снова.пуста else { throw Сбой.повтор }
        }
        print("Подтверждение ввода восстановлено на всех 48 границах")
        let обрыв = каталог.appendingPathComponent("обрыв.raw")
        // Второй обрыв во время фиксации решения FUMA повторить событие.
        try Data(полная.prefix(5 * 49)).write(to: хвост)
        do {
            var очередь = try ОчередьВвода(диск: стенд)
            guard очередь.подтвердить(2, принято: 2) else { throw Сбой.повтор }
        }
        let повтор = try Data(contentsOf: хвост)
        guard повтор.count == 6 * 49, повтор[245] == 4 else { throw Сбой.снимок }
        for длина in 1..<49 {
            let часть = Data(повтор.prefix(245 + длина))
            try часть.write(to: хвост)
            do {
                var очередь = try ОчередьВвода(диск: стенд)
                guard !очередь.подтвердить(4, принято: 4), !очередь.подтвердить(4, принято: 2),
                      очередь.передать() == nil, try Data(contentsOf: хвост) == часть,
                      очередь.подтвердить(2, принято: 2), try Data(contentsOf: хвост) == повтор
                else { throw Сбой.повтор }
            }
            var снова = try ОчередьВвода(диск: стенд)
            guard снова.подтвердить(2, принято: 2), снова.передать() == образец,
                  снова.подтвердить(4, принято: 4), снова.передать() == вторая,
                  снова.подтвердить(6, принято: 6), снова.пуста else { throw Сбой.повтор }
        }
        // Повреждение данных или контрольной суммы исключает автоматическое дополнение.
        for смещение in 1..<48 {
            var повреждённый = Data(повтор.dropLast())
            повреждённый[245 + смещение] ^= 1
            try повреждённый.write(to: хвост)
            do {
                _ = try ОчередьВвода(диск: стенд)
                throw Сбой.повтор
            } catch CocoaError.fileReadCorruptFile {}
            guard try Data(contentsOf: хвост) == повреждённый else { throw Сбой.снимок }
        }
        print("Разрешение повтора восстановлено на всех 48 границах, 47 повреждений отклонены")
        let много = каталог.appendingPathComponent("много.raw")
        try FileManager.default.copyItem(at: диск, to: много)
        do {
            var очередь = try ОчередьВвода(диск: много)
            for i in 0..<257 {
                guard очередь.добавить(Data(repeating: UInt8(i % 251), count: 16)) else { throw Сбой.повтор }
            }
        }
        let страницы = каталог.appendingPathComponent("страницы.fumos")
        try ОчередьВвода.сохранитьОбраз(остановленныйДиск: много, в: страницы)
        let цель = каталог.appendingPathComponent("две-страницы")
        let новый = try ОчередьВвода.восстановитьОбраз(страницы, каталог: цель)
        do {
            var ввод = try ОчередьВвода(диск: новый)
            let версия: UInt64 = 0x52 << 56
            guard !ввод.подтвердитьГостя(2, заголовок: 2),
                  !ввод.подтвердитьГостя(2, заголовок: (0x51 << 56) | 2),
                  ввод.подтвердитьГостя(2, заголовок: версия | 2) else { throw Сбой.повтор }
            for i in 0..<257 {
                let конец = UInt64(4 + i * 2)
                guard ввод.передать() == Data(repeating: UInt8(i % 251), count: 16),
                      !ввод.подтвердитьГостя(конец, заголовок: версия | UInt64(i % 256) << 48 | конец),
                      ввод.подтвердитьГостя(конец, заголовок: версия | UInt64((i+1) % 256) << 48 | конец)
                else { throw Сбой.повтор }
            }
            guard ввод.пуста else { throw Сбой.повтор }
        }
        let обрезка = try FileHandle(forUpdating: страницы)
        try обрезка.truncate(atOffset: обрезка.seekToEnd() - 1)
        try обрезка.close()
        do {
            _ = try ОчередьВвода.восстановитьОбраз(страницы, каталог: каталог.appendingPathComponent("обрезка"))
            throw Сбой.повтор
        } catch CocoaError.fileReadCorruptFile {}
        print("Две страницы очереди, 257 событий по порядку, обрыв отвергнут")
        var повреждение = try Data(contentsOf: диск)
        повреждение[4095] = 1
        try повреждение.write(to: обрыв, options: .withoutOverwriting)
        do {
            _ = try ДискРедактора(обрыв)
            throw Сбой.снимок
        } catch CocoaError.fileReadCorruptFile {}
        guard try Data(contentsOf: обрыв) == повреждение else { throw Сбой.снимок }
        // Последний сектор свободен, но двух страниц для поиска конца уже нет.
        let край = каталог.appendingPathComponent("край.raw")
        try Data().write(to: край, options: .withoutOverwriting)
        let размер = выдачаРедактора[1]
        let файлКрая = try FileHandle(forUpdating: край)
        try файлКрая.truncate(atOffset: размер)
        try файлКрая.seek(toOffset: размер - 8192)
        try файлКрая.write(contentsOf: Data([1]))
        try файлКрая.close()
        _ = try ДискРедактора(край)
        let проверка = try FileHandle(forReadingFrom: край)
        guard try проверка.seekToEnd() == размер * 2 else { throw Сбой.снимок }
        try проверка.seek(toOffset: размер - 8192)
        guard try проверка.read(upToCount: 1) == Data([1]) else { throw Сбой.снимок }
        try проверка.close()
        var прошлыйКадр: Data?
        let ввод = 22
        guard ОчередьВвода.возврат(код: 49, сдвиг: false) == nil else { throw Сбой.повтор }
        var стараяГраница: UInt64?
        var пропущено = 0
        let измерятьГостя = ProcessInfo.processInfo.environment["FUMA_GUEST_TIMING"] == "1"
        var всеМетки = [[UInt64]]()
        var замеры = [(нс: UInt64, шаг: Int, ввод: Int, маска: UInt64, проверка: UInt64, подтверждение: UInt64, выдача: UInt64, ожидание: UInt64, чтение: UInt64)]()
        var записано = 0
        var строка = [UInt8]()
        let доРазрешения = ProcessInfo.processInfo.environment["FUMA_DROP_INPUT_GRANT"] == "1"
        // Нечётная граница сохраняет пары «символ и удаление» по обе стороны обрыва.
        let доОбрыва = ProcessInfo.processInfo.environment["FUMA_LAST_INPUT_SLOT"] == "1" ? 255 : 129
        let послеОбрыва = 256 - доОбрыва
        let областьПроверки = 1024 * 1024
        let повторы = ProcessInfo.processInfo.environment["FUMA_PROFILE_REPLAY"] == "1" ? 5 : 0
        let длинный = каталог.appendingPathComponent("длинный.raw")
        let безОсновы = каталог.appendingPathComponent("без-основы.raw")
        var основа = try Data(contentsOf: диск)
        основа[512] = 255
        try основа.write(to: безОсновы, options: .withoutOverwriting)
        for шаг in -5...(ввод + 1 + повторы) {
            текущийШаг = шаг
            let неверныйПакет = шаг < -1
            var запросовПакета = 0
            let невернаяГраница = шаг == ввод + 1
            let профиль = шаг > ввод + 1
            // VZ освобождает дескриптор предыдущей машины асинхронно.
            if шаг > 0 || (-4 ... -2).contains(шаг) { try await Task.sleep(for: .milliseconds(100)) }
            if шаг == 7 {
                let копия = каталог.appendingPathComponent("перенос")
                let исходный = диск
                let образ = каталог.appendingPathComponent("состояние.fumos")
                try ОчередьВвода.сохранитьОбраз(остановленныйДиск: исходный, в: образ)
                let размер = try FileHandle(forReadingFrom: образ).seekToEnd()
                guard размер % 4096 == 0 else { throw Сбой.проверкаСнимка(строка: #line) }
                let корень = try FileHandle(forReadingFrom: образ)
                try корень.seek(toOffset: размер - 4096 + 16)
                guard let поля = try корень.read(upToCount: 24), поля.count == 24 else { throw Сбой.проверкаСнимка(строка: #line) }
                try корень.close()
                let граница = UInt64(2 + 2 * записано + пропущено)
                let намерение = доРазрешения ? граница : граница - 2
                let ожидаемые: [UInt64] = [UInt64(послеОбрыва + (доРазрешения ? 0 : 1)), намерение, намерение]
                guard ожидаемые.map({ $0.littleEndian }).withUnsafeBytes({ Data($0) }) == поля else {
                    throw Сбой.повтор
                }
                print("Корень очереди", ожидаемые)
                for позиция in [UInt64(512), размер - 8192, размер - 1] {
                    let битый = каталог.appendingPathComponent("повреждение-\(позиция)")
                    try FileManager.default.copyItem(at: образ, to: битый)
                    let файл = try FileHandle(forUpdating: битый)
                    try файл.seek(toOffset: позиция)
                    guard let байт = try файл.read(upToCount: 1)?.first else { throw Сбой.проверкаСнимка(строка: #line) }
                    try файл.seek(toOffset: позиция)
                    try файл.write(contentsOf: Data([байт ^ 1]))
                    try файл.close()
                    do {
                        _ = try ОчередьВвода.восстановитьОбраз(битый, каталог: копия)
                        throw Сбой.повтор
                    } catch CocoaError.fileReadCorruptFile {}
                    guard !FileManager.default.fileExists(atPath: копия.path) else { throw Сбой.повтор }
                }
                диск = try ОчередьВвода.восстановитьОбраз(образ, каталог: копия)
                for путь in [образ, диск] {
                    var данные = stat()
                    guard stat(путь.path, &данные) == 0 else { throw Сбой.проверкаСнимка(строка: #line) }
                    print("Физический объём", путь.lastPathComponent, данные.st_blocks * 512)
                    guard данные.st_blocks * 512 < данные.st_size / 2 else { throw Сбой.проверкаСнимка(строка: #line) }
                }
                guard FileManager.default.contentsEqual(atPath: исходный.path, andPath: диск.path),
                      !(try ОчередьВвода(диск: исходный)).пуста,
                      !(try ОчередьВвода(диск: диск)).пуста else { throw Сбой.повтор }
                do {
                    _ = try ОчередьВвода.снимок(остановленныйДиск: исходный, каталог: копия)
                    throw Сбой.повтор
                } catch let ошибка as POSIXError where ошибка.code == .EEXIST {}
                print("Холодный перенос диска с неподтверждённым вводом")
            }
            if шаг == 1 || шаг == 4 || шаг == 5 {
                // На копии теряем крайний сектор, первую копию другой пары и всё после заголовка второй копии третьей пары.
                let утрата = try FileHandle(forUpdating: диск)
                let сектор = 2 + 2 * записано + пропущено - (шаг == 4 ? 2 : 1)
                let оставить = шаг == 5 ? 24 : 0
                try утрата.seek(toOffset: UInt64(сектор * 512 + оставить))
                try утрата.write(contentsOf: Data(repeating: 0, count: 512 - оставить))
                try утрата.synchronize()
                try утрата.close()
            }
            if шаг == 2 {
                // Дописываем снимок старого формата с отличимым текстом ZB.
                let файл = try FileHandle(forUpdating: диск)
                try файл.seek(toOffset: UInt64((1 + 2 * записано + пропущено) * 512))
                guard var прежний = try файл.read(upToCount: 512), прежний.count == 512 else { throw Сбой.проверкаСнимка(строка: #line) }
                for i in [4, 12, 20] { прежний.resetBytes(in: i..<(i + 4)) }
                стараяГраница = UInt64(3 + 2 * записано + пропущено)
                прежний[25] = 90
                прежний[471] = 255 // До появления CRC позиция ролика не определена.
                try файл.write(contentsOf: прежний)
                try файл.synchronize()
                try файл.close()
                пропущено += 1
            }
            if шаг == 17 {
                // На тестовом диске теряем одиночный сектор, конец страницы и три полные страницы.
                let порча = try FileHandle(forUpdating: диск)
                for диапазон in [5..<6, 15..<16, 24..<48] {
                    try порча.seek(toOffset: UInt64(диапазон.lowerBound * 512))
                    try порча.write(contentsOf: Data(repeating: 0, count: диапазон.count * 512))
                }
                try порча.synchronize()
                try порча.close()
                // На копии диска имитируем повтор сектора и обрывы через границу страницы.
                let файл = try FileHandle(forUpdating: диск)
                try файл.seek(toOffset: UInt64((1 + 2 * записано + пропущено) * 512))
                guard let образец = try файл.read(upToCount: 512), образец.count == 512 else { throw Сбой.проверкаСнимка(строка: #line) }
                try файл.seek(toOffset: 1024)
                guard let повтор = try файл.read(upToCount: 512), повтор.count == 512 else { throw Сбой.проверкаСнимка(строка: #line) }
                for длина in [512, 5, 12, 24, 32, 63] {
                    var обрывок = образец
                    let сектор = 2 + 2 * записано + пропущено
                    if длина == 512 {
                        обрывок = повтор
                    } else {
                        withUnsafeBytes(of: UInt32(сектор).littleEndian) { обрывок.replaceSubrange(12..<16, with: $0) }
                        обрывок[25] ^= 1
                    }
                    try файл.seek(toOffset: UInt64(сектор * 512))
                    try файл.write(contentsOf: обрывок.prefix(длина))
                    пропущено += 1
                }
                try файл.synchronize()
                try файл.close()
            }
            if шаг == 3 {
                // От старого снимка осталась полезная нагрузка без счётчика листов.
                let файл = try FileHandle(forUpdating: диск)
                let сектор = 2 + 2 * записано + пропущено
                try файл.seek(toOffset: UInt64(сектор * 512 + 25))
                try файл.write(contentsOf: Data([65]))
                try файл.synchronize()
                try файл.close()
                пропущено += 1
            }
            if шаг == 18 {
                // Три страницы с верными CRC, но недопустимыми полями листа.
                let файл = try FileHandle(forUpdating: диск)
                let начало = 2 + 2 * записано + пропущено
                try файл.seek(toOffset: UInt64((начало - 1) * 512))
                guard let основа = try файл.read(upToCount: 512), основа.count == 512 else { throw Сбой.проверкаСнимка(строка: #line) }
                for номер in начало..<(начало + 24) {
                    var запись = основа
                    withUnsafeBytes(of: UInt32(номер).littleEndian) { запись.replaceSubrange(12..<16, with: $0) }
                    switch номер - начало {
                    case 22: запись[471] = 12
                    case 23: запись[471] = 255
                    default: запись[[0, 8, 16, 24][номер % 4]] = 255
                    }
                    запись.resetBytes(in: 20..<24)
                    let сумма = запись.withUnsafeBytes { UInt32(crc32(0, $0.bindMemory(to: UInt8.self).baseAddress, 512)) }
                    withUnsafeBytes(of: сумма.littleEndian) { запись.replaceSubrange(20..<24, with: $0) }
                    try проверитьЗаголовок(запись, 0, 1, сектор: номер)
                    try файл.write(contentsOf: запись)
                    пропущено += 1
                }
                try файл.synchronize()
                try файл.close()
            }
            let источник = шаг == -1 ? безОсновы : диск
            let до = Data(try Data(contentsOf: источник, options: .alwaysMapped).prefix(областьПроверки))
            if шаг == ввод + 2 {
                try длинныйЖурнал(диск, длинный, (2 * записано + пропущено) * 512)
            }
            let подключение = DispatchTime.now().uptimeNanoseconds
            let носитель = профиль ? длинный : источник
            let файл = try ДискРедактора(носитель)
            defer { withExtendedLifetime(файл) {} }
            if невернаяГраница {
                файл.устройство.blockDeviceIdentifier = "FUM10000000000000009"
            }
            let настройки = конфигурация(ресурсы, файл)
            let кадры = каталог.appendingPathComponent(UUID().uuidString)
            try FileManager.default.createDirectory(at: кадры, withIntermediateDirectories: false)
            defer { try? FileManager.default.removeItem(at: кадры) }
            let имя = кадры.appendingPathComponent(String(шаг)).path
            let прервать = [0, 6, 14, 16].contains(шаг)
            let порция = [6: доОбрыва, 7: послеОбрыва, 16: 40, 18: 257, 21: 7][шаг] ?? ((0..<ввод).contains(шаг) ? 1 : 0)
            let профильГостя = измерятьГостя && порция > 0
            var меткиГостя = [[UInt64]]()
            var решенияГостя = [Data]()
            var выдачи = [(смещение: Int, новаяПорция: Int)]()
            var началоВвода: UInt64?
            var выдано: UInt64?
            var принятЗапрос: UInt64?
            // Каждый запуск восстанавливает очередь только с диска.
            var очередь = try ОчередьВвода(диск: источник)
            guard очередь.пуста == (шаг != 7) else { throw Сбой.повтор }
            // На шаге 16 следующая порция приходит после отправки первой клавиши.
            // Вся страница поступает до запуска. На шаге 7 клавиши не добавляем.
            let добавить = [6: 256, 7: 0, 16: 1][шаг] ?? порция
            var клавишиГруппы = [Data]()
            for i in 0..<добавить {
                var событие = Data(repeating: 0, count: 16)
                событие[0] = 2
                событие[8] = UInt8(65 + шаг)
                if шаг == 6 {
                    switch i {
                    case доОбрыва - 1: событие[8] = 71
                    case 255: событие[8] = 72
                    default:
                        let j = i < доОбрыва ? i : i - доОбрыва
                        if j.isMultiple(of: 2) { событие[8] = UInt8(97 + (j / 2) % 26) }
                        else { событие[0] = 5; событие[8] = 42 }
                    }
                }
                if шаг == 8 || шаг == 19 || (шаг == 21 && i < 6) {
                    guard let клавиша = ОчередьВвода.возврат(код: 36, сдвиг: шаг != 8),
                          клавиша == ОчередьВвода.возврат(код: 76, сдвиг: шаг != 8)
                    else { throw Сбой.повтор }
                    событие = клавиша
                }
                if шаг == 18 && i < 256 {
                    if i.isMultiple(of: 2) { событие[8] = 88 }
                    else { событие[0] = 5; событие[8] = 42 }
                }
                if шаг == 18 { клавишиГруппы.append(событие) }
                guard очередь.добавить(событие) else { throw Сбой.проверкаСнимка(строка: #line) }
            }
            var отправлено = 0
            var страницВвода = 0
            var потеряноРазрешение = false
            var основа: UInt64?
            var сбойПодтверждения = false
            let готов = DispatchSemaphore(value: 0)
            var моментМаски: UInt64?
            var версии = [ПробаVirtIO.ЛистГостя]()
            var первый: Data?
            var последний: Data?
            let устройство = ПробаVirtIO.медиа([ресурсы.appendingPathComponent("MacOS/import").path,
                                                  имя + ".mp4", имя + ".raw"]) { _, кадр, текст, сектор, заголовок, лист, _ in
                let получено = DispatchTime.now().uptimeNanoseconds
                версии.append(лист)
                if неверныйПакет {
                    запросовПакета += 1
                    guard запросовПакета == 1 else { return Data(count: 512) }
                    var пакет = Data(count: 4608)
                    пакет[0] = 1
                    if шаг <= -4 {
                        пакет[512] = 6
                        пакет[шаг == -5 ? 521 : 520] = шаг == -5 ? 1 : 2
                    } else {
                        пакет[3] = шаг == -3 ? 255 : 2
                        пакет[512] = 2
                        пакет[520] = 65
                    }
                    return пакет
                }
                if шаг == 2 && основа == nil && кадр != 0 {
                    print("Ошибка начального кадра старого снимка", кадр)
                    сбойПодтверждения = true
                    return Data(count: 512)
                }
                let принято = заголовок & 0x0000_ffff_ffff_ffff
                let позиция = UInt8(truncatingIfNeeded: заголовок >> 48)
                guard заголовок >> 56 == 0x52, позиция == UInt8(отправлено % 256) else {
                    print("Неверная позиция очереди FUMOS", шаг, заголовок >> 48, отправлено)
                    сбойПодтверждения = true
                    return Data(repeating: 0, count: 512)
                }
                if основа == nil {
                    основа = сектор
                    let пропуск: UInt64 = [3: 1, 17: 6, 18: 24][шаг] ?? 0
                    if принято + пропуск != сектор { сбойПодтверждения = true }
                }
                // Две стороны границы — нет подтверждения предыдущего события либо разрешения следующего.
                let обрывСтраницы = шаг == 6 && отправлено == порция
                let потеря = обрывСтраницы && (!доРазрешения || потеряноРазрешение)
                let доПодтверждения = DispatchTime.now().uptimeNanoseconds
                if (!потеря && !очередь.подтвердитьГостя(сектор, заголовок: заголовок)) || сектор != (основа ?? 0) + UInt64(2 * отправлено) {
                    сбойПодтверждения = true
                }
                let подтверждено = DispatchTime.now().uptimeNanoseconds
                var ответ = Data(repeating: 0, count: 512)
                if let начало = началоВвода {
                    guard let выдача = выдано, let запрос = принятЗапрос,
                          начало <= выдача, выдача <= запрос, запрос <= получено else {
                        сбойПодтверждения = true
                        return nil
                    }
                    замеры.append((подтверждено - начало, шаг, отправлено, получено - начало,
                                   доПодтверждения - получено, подтверждено - доПодтверждения,
                                   выдача - начало, запрос - выдача, получено - запрос))
                    выдано = nil
                    принятЗапрос = nil
                    началоВвода = nil
                }
                if первый == nil {
                    моментМаски = DispatchTime.now().uptimeNanoseconds
                    первый = текст
                }
                if обрывСтраницы && доРазрешения && !потеряноРазрешение {
                    // Намерение уже синхронизировано. Гость не получает разрешения читать запись.
                    guard очередь.передатьСтраницу()?.count == 512 else {
                        сбойПодтверждения = true
                        return nil
                    }
                    потеряноРазрешение = true
                }
                if let пакет = очередь.передатьСтраницу() {
                    ответ = пакет
                    if пакет.count == 4608 {
                        страницВвода += 1
                        if шаг == 6 || шаг == 7 {
                            guard пакет[1] == 0, Int(пакет[2]) + 1 == (шаг == 6 ? 256 : послеОбрыва) else {
                                сбойПодтверждения = true
                                return nil
                            }
                        }
                    }
                    отправлено += 1
                    if шаг == 16 && отправлено == 1 {
                        for _ in 1..<порция {
                            guard очередь.добавить(Data(пакет[512..<528])) else { return nil }
                        }
                    }
                    if профильГостя {
                        выдачи.append((Int(сектор & 7), пакет.count == 4608 ? Int(пакет[2]) + 1 : 0))
                        ответ[504] = 0xa7
                    }
                    началоВвода = DispatchTime.now().uptimeNanoseconds
                } else if порция > 0 {
                    if последний == nil {
                        последний = текст
                        if прервать { готов.signal() }
                    }
                    if прервать { ответ[0] = 255 }
                }
                return ответ
            }
            if профильГостя {
                устройство.извлечьМетки = { блок in
                    guard началоВвода != nil, блок[17] <= 198 else { return }
                    if блок[17] <= 182 {
                        решенияГостя.append(Data(блок[200..<216]))
                        блок.resetBytes(in: 200..<216)
                    }
                    меткиГостя.append(прочитатьМетки(блок))
                    блок.resetBytes(in: 216..<272)
                }
            }
            устройство.границаМаски = { получен in
                guard началоВвода != nil else { return }
                if получен { принятЗапрос = DispatchTime.now().uptimeNanoseconds }
                else { выдано = DispatchTime.now().uptimeNanoseconds }
            }
            настройки.customVirtioDevices = [устройство.подключить()]
            try настройки.validate()
            let гость = VZVirtualMachine(configuration: настройки)
            defer { withExtendedLifetime(устройство) {} }
            let запуск = DispatchTime.now().uptimeNanoseconds
            try await гость.start()
            let срок = ContinuousClock.now.advanced(by: .seconds(порция >= 127 ? 30 : 5))
            var остановлен = false
            while гость.state == .running && ContinuousClock.now < срок {
                if прервать && готов.wait(timeout: .now()) == .success {
                    try await гость.stop()
                    остановлен = true
                    break
                }
                try await Task.sleep(for: .milliseconds(10))
            }
            if шаг == 6 && потеряноРазрешение != доРазрешения { throw Сбой.повтор }
            if шаг == 6 || шаг == 7 {
                guard страницВвода == 1 else { throw Сбой.повтор }
                print("Ввод до и после потери страницы", шаг, отправлено)
            }
            if профильГостя {
                guard меткиГостя.count == замеры.filter({ $0.шаг == шаг }).count else {
                    print("Ошибка сопоставления меток гостя", шаг, меткиГостя.count)
                    throw Сбой.повтор
                }
                всеМетки.append(contentsOf: меткиГостя)
            }
            if профильГостя && шаг == 18 {
                let эталонДопуска = Data([1] + Array(repeating: UInt8(0), count: 14) + [1])
                guard !решенияГостя.isEmpty, решенияГостя.allSatisfy({ $0 == эталонДопуска })
                else { print("Ошибка допуска подготовки в FUMOS", решенияГостя.count); throw Сбой.повтор }
                print("Допуск подготовки в FUMOS", решенияГостя.count, "строк по 16 решений")
                guard меткиГостя.count == порция else { throw Сбой.повтор }
                // Моделируем группировку после замера. Реальный FLUSH всё ещё на каждую пару.
                guard выдачи.count == порция, sizePolicy.count == 40, groupPolicy.count == 192 else {
                    throw Сбой.повтор
                }
                var осталось = 0, групп = 0, позиция = 0
                while позиция < выдачи.count {
                    let (начало, новых) = выдачи[позиция]
                    if осталось == 0 { осталось = новых }
                    else if новых != 0 { throw Сбой.повтор }
                    let n = sizePolicy[min(4, осталось) * 8 + начало]
                    guard n > 0, n <= осталось, n <= 4, позиция + n <= выдачи.count,
                          n == 1 || начало + n * 2 <= 8 else { throw Сбой.повтор }
                    for j in 1..<n {
                        let следующая = выдачи[позиция + j]
                        guard следующая.новаяПорция == 0, следующая.смещение == начало + 2 * j
                        else { throw Сбой.повтор }
                    }
                    for длина in 0...n {
                        let индекс = ((n - 1) * 16 + (1 << длина) - 1) * 3
                        guard groupPolicy[индекс] == 0,
                              groupPolicy[индекс + 1] == (длина == n ? n + 1 : 6),
                              groupPolicy[индекс + 2] == длина + 1 else { throw Сбой.повтор }
                    }
                    групп += 1
                    осталось -= n
                    позиция += n
                }
                guard осталось == 0, групп < порция else { throw Сбой.повтор }
                print("Этап ввода группы FUMA", групп, "из", порция, "модель")
            }
            if шаг == 16 || шаг == 18 {
                print("Страниц ввода", страницВвода, "за событий", порция)
                guard страницВвода == 2 else { throw Сбой.повтор }
            }
            if сбойПодтверждения || очередь.пуста != (шаг != 6) || отправлено != порция {
                print("Неверная граница подтверждения ввода", шаг, String(describing: основа), отправлено)
                throw Сбой.проверкаСнимка(строка: #line)
            }
            if невернаяГраница || шаг == -1 || неверныйПакет {
                if гость.canStop { try await гость.stop(); throw Сбой.загрузка }
                let итог = try Data(contentsOf: источник, options: .alwaysMapped)
                guard гость.state == .stopped, первый == nil, итог.prefix(до.count) == до,
                      итог.dropFirst(до.count).allSatisfy({ $0 == 0 }) else { throw Сбой.проверкаСнимка(строка: #line) }
                if неверныйПакет {
                    guard запросовПакета == 1 else { throw Сбой.повтор }
                    if шаг <= -4 { print("FUMOS отклонил Return без записи", шаг == -5 ? 256 : 2) }
                    else { print("FUMOS отклонил такт без записи", шаг == -3 ? 255 : 2) }
                    continue
                }
                print(шаг == -1 ? "FUMOS отклонил повреждённую основу без записи" : "FUMOS отклонил границу 9 без записи")
                continue
            }
            guard гость.state == .stopped, остановлен == прервать, let первый else {
                print("Ошибка завершения VM, шаг", шаг, "состояние", гость.state.rawValue,
                      "остановка", остановлен, "ожидалась", прервать, "маска", первый != nil,
                      "срок истёк", ContinuousClock.now >= срок)
                if гость.canStop { try await гость.stop() }
                throw Сбой.загрузка
            }
            let журнал = try Data(contentsOf: носитель, options: .alwaysMapped)
            guard !версии.isEmpty else { throw Сбой.проверкаСнимка(строка: #line) }
            for лист in версии {
                if лист.граница == 2 {
                    guard лист.номер == 0, лист.текст.isEmpty else { throw Сбой.проверкаСнимка(строка: #line) }
                    continue
                }
                guard лист.граница >= 4, лист.граница <= журнал.count / 512 else { throw Сбой.проверкаСнимка(строка: #line) }
                // Проверяем ту копию, которая пережила обрыв записи.
                var начало = (Int(лист.граница) - 1) * 512
                if лист.граница != стараяГраница {
                    do { try проверитьЗаголовок(журнал, начало, 1) }
                    catch {
                        начало -= 512
                        try проверитьЗаголовок(журнал, начало, 2)
                    }
                }
                let поле = начало + 24 + 61 * Int(лист.номер)
                guard журнал[начало] == лист.номер, журнал[поле] == лист.текст.utf8.count,
                      журнал[(поле + 1)..<(поле + 1 + лист.текст.utf8.count)].elementsEqual(лист.текст.utf8)
                else { print("Ошибка текста VirtIO", шаг, лист.граница); throw Сбой.проверкаСнимка(строка: #line) }
            }
            print("Листы VirtIO", шаг, версии.count)
            if let прошлыйКадр, (прошлыйКадр != первый) != (шаг == 2) { throw Сбой.повтор }
            if профиль {
                guard let моментМаски else { throw Сбой.загрузка }
                print("Восстановление", шаг, "подключение и настройка, нс", запуск - подключение,
                      "запуск до маски, нс", моментМаски - запуск)
                continue
            }
            if шаг == 1 {
                for масштаб in [20, 26, 10] {
                    try await проверитьMetal(первый, масштаб: масштаб)
                }
            }
            let после = try Data(contentsOf: диск, options: .alwaysMapped)
            guard после.count == 4096 + 64 * 1024 * 1024 else { throw Сбой.проверкаСнимка(строка: #line) }
            if шаг < ввод {
                let начало = (2 + 2 * записано + пропущено) * 512
                guard let последний, последний != первый,
                      после[..<начало] == до[..<начало] else { throw Сбой.проверкаСнимка(строка: #line) }
                if шаг == 18 {
                    let файл = try FileHandle(forReadingFrom: диск)
                    defer { try? файл.close() }
                    try файл.seek(toOffset: 17)
                    var номер = UInt64(начало / 512), осталось = порция
                    while осталось > 0 {
                        let n = sizePolicy[min(4, осталось) * 8 + Int(номер & 7)]
                        guard ОчередьВвода.маскаПар(файл, сектор: номер, число: n) == (1 << n) - 1
                        else { throw Сбой.проверкаСнимка(строка: #line) }
                        номер += UInt64(n * 2)
                        осталось -= n
                    }
                    guard try файл.offset() == 17 else { throw Сбой.проверкаСнимка(строка: #line) }
                    let база = (начало + 4095) / 4096 * 4096
                    let страница = Data(после[база..<(база + 4096)])
                    let адрес = UInt64(база / 512)
                    let смещение = (база - начало) / 1024
                    let группа = Array(клавишиГруппы[смещение..<(смещение + 4)])
                    func проверить(_ блок: Data, _ принято: Int?) throws {
                        try проверитьОбрывГруппы(диск, основа: Data(после.prefix(4096)), адрес: адрес,
                                               блок: блок, события: группа, принято: принято)
                    }
                    for длина in 0...4 {
                        var обрыв = страница
                        обрыв.resetBytes(in: (длина * 1024)..<4096)
                        try проверить(обрыв, длина)
                        guard ОчередьВвода.маскаПар(обрыв, сектор: адрес) == (1 << длина) - 1 else { throw Сбой.проверкаСнимка(строка: #line) }
                    }
                    var разрыв = страница
                    разрыв.resetBytes(in: 1024..<2048)
                    guard ОчередьВвода.маскаПар(разрыв, сектор: адрес) == 13,
                          groupPolicy[(3 * 16 + 13) * 3 + 2] == 6,
                          ОчередьВвода.маскаПар(страница, сектор: адрес + 8) == nil else { throw Сбой.проверкаСнимка(строка: #line) }
                    for байт in [0, 511, 512, 2047, 4095] {
                        var порча = страница
                        порча[байт] ^= 1
                        guard ОчередьВвода.маскаПар(порча, сектор: адрес) == nil else { throw Сбой.проверкаСнимка(строка: #line) }
                    }
                    var разные = страница
                    разные[25] ^= 1
                    разные.resetBytes(in: 20..<24)
                    let crc = разные.withUnsafeBytes { UInt32(crc32(0, $0.bindMemory(to: UInt8.self).baseAddress, 512)) }
                    withUnsafeBytes(of: crc.littleEndian) { разные.replaceSubrange(20..<24, with: $0) }
                    try проверитьЗаголовок(разные, 0, 2, сектор: база / 512)
                    guard ОчередьВвода.маскаПар(разные, сектор: адрес) == nil else { throw Сбой.проверкаСнимка(строка: #line) }
                    try проверить(разные, nil)
                    try проверить(разрыв, nil)
                    try проверить(Data(страница.prefix(1536)), nil)
                    func одиночная(_ данные: Data, _ принято: Int?) throws {
                        try проверитьОбрывГруппы(диск, основа: Data(после.prefix(4096)), адрес: адрес,
                                               блок: данные, события: группа, принято: принято, одиночная: true)
                    }
                    try одиночная(Data(count: 1024), 0)
                    try одиночная(Data(страница.prefix(1024)), 1)
                    try одиночная(Data(разные.prefix(1024)), nil)
                    try одиночная(Data(страница.prefix(512)), nil)
                    print("Пары секторов гостя", порция, "проверены")
                }
                for i in 0..<порция {
                    let позиция = (2 + 2 * записано + пропущено) * 512
                    try проверитьЗаголовок(после, позиция, 2)
                    try проверитьЗаголовок(после, позиция + 512, 1)
                    for часть in [0..<4, 8..<12, 16..<20, 24..<512] {
                        let a = позиция + часть.lowerBound
                        let b = позиция + часть.upperBound
                        guard после[a..<b] == после[(a + 512)..<(b + 512)] else { throw Сбой.проверкаСнимка(строка: #line) }
                    }
                    записано += 1
                    if шаг == 21 {
                        // От двух листов до семи, затем первая запись новой группы и V.
                        let листов = i < 5 ? i + 3 : 1
                        guard после[позиция] == листов - 1, после[позиция + 8] == листов,
                              после[позиция + 24 + 61 * (листов - 1)] == (i == 6 ? 1 : 0),
                              после[позиция + 25] == (i < 5 ? 90 : (i == 5 ? 0 : 86))
                        else { throw Сбой.проверкаСнимка(строка: #line) }
                        if i == 6 { print("Shift+Return после семи листов и ввод V") }
                        continue
                    }
                    guard после[позиция + 25] == (шаг >= 2 ? 90 : 65) else { throw Сбой.проверкаСнимка(строка: #line) }
                    if шаг >= 19 {
                        guard после[позиция] == 1, после[позиция + 8] == 2,
                              после[позиция + 24] == строка.count,
                              после[(позиция + 25)..<(позиция + 25 + строка.count)].elementsEqual(строка),
                              после[позиция + 85] == шаг - 19,
                              после[позиция + 86] == (шаг == 19 ? 0 : 85)
                        else { throw Сбой.проверкаСнимка(строка: #line) }
                        print("Return и Shift+Return", шаг)
                        continue
                    }
                    if шаг == 2 { строка[0] = 90 }
                    if [6, 7, 18].contains(шаг) && i < порция - 1 {
                        if i.isMultiple(of: 2) { строка.append(шаг == 18 ? 88 : UInt8(97 + (i / 2) % 26)) }
                        else { строка.removeLast() }
                    } else { строка.append(шаг == 8 ? 10 : UInt8(65 + шаг)) }
                    guard после[позиция + 8] == 1, после[позиция + 24] == строка.count,
                          после[(позиция + 25)..<(позиция + 25 + строка.count)].elementsEqual(строка) else {
                        print("Расхождение листа", шаг, i, после[позиция + 24])
                        throw Сбой.проверкаСнимка(строка: #line)
                    }
                }
                guard после[((2 + 2 * записано + пропущено) * 512)..<областьПроверки].allSatisfy({ $0 == 0 }) else { throw Сбой.проверкаСнимка(строка: #line) }
                if шаг == 0 {
                    // Первая ячейка A без каретки, которая сама даёт непрозрачные пиксели.
                    guard последний.count == 1600 * 240 else { throw Сбой.контраст }
                    let буква = stride(from: 180, to: последний.count, by: 1600).flatMap {
                        последний[$0..<($0 + 20)]
                    }
                    guard буква.contains(255), буква.contains(0),
                          буква.contains(where: { $0 > 0 && $0 < 255 }) else { throw Сбой.контраст }
                }
                прошлыйКадр = последний
            } else if до != после.prefix(областьПроверки) { throw Сбой.проверкаСнимка(строка: #line) }
            print("FUMOS", шаг, записано, остановлен, после.count)
        }
        текущийШаг = nil
        guard замеры.allSatisfy({ $0.выдача + $0.ожидание + $0.чтение == $0.маска }),
              замеры.allSatisfy({ $0.маска + $0.проверка + $0.подтверждение == $0.нс }),
              замеры.count == записано, let пик = замеры.max(by: { $0.нс < $1.нс }) else { throw Сбой.повтор }
        if измерятьГостя {
            let вводы = замеры
            let порция = вводы.count
            guard всеМетки.count == порция else { throw Сбой.повтор }
            var сбросы = [UInt64]()
            var входы = "", эталон = ""
            let максимум = вводы.map(\.ожидание).max()
            for (замер, ряд) in zip(вводы, всеМетки) {
                guard ряд.count == 7, ряд[6] > 0, ряд[0] > 0, ряд.prefix(6).elementsEqual(ряд.prefix(6).sorted())
                else { throw Сбой.повтор }
                let этапы = (1...5).map { (ряд[$0] - ряд[$0 - 1]) * 1_000_000_000 / ряд[6] }
                guard замер.ожидание > 0 else { throw Сбой.повтор }
                сбросы.append(этапы[3])
                for порог: UInt64 in [50, 90] {
                    входы += "[\(этапы[3]),\(замер.ожидание),\(порог)]\n"
                    эталон += этапы[3] * 100 / замер.ожидание >= порог ? "1\n" : "0\n"
                }
                if замер.ожидание == максимум || замер.нс == пик.нс || замер.нс > 100_000_000 {
                    print("Этап ввода гость", замер.шаг, замер.ввод, "всего", замер.нс, "ожидание", замер.ожидание, "нс", этапы)
                }
            }
            try Data(входы.utf8).write(to: каталог.appendingPathComponent("flush.inputs"))
            try Data(эталон.utf8).write(to: каталог.appendingPathComponent("flush.expected"))
            сбросы.sort()
            print("Этап ввода FLUSH нс", сбросы.count, "p50", сбросы[(порция - 1) / 2],
                  "p95", сбросы[(95 * порция - 1) / 100], "max", сбросы[порция - 1],
                  "сумма", сбросы.reduce(0, +), "ожидание", вводы.map(\.ожидание).reduce(0, +))
        }
        let задержки = замеры.map(\.нс).sorted()
        print("Ввод → маска, нс", записано, "p50", задержки[(записано - 1) / 2],
              "p95", задержки[(95 * записано - 1) / 100], "max", пик.нс,
              "шаг", пик.шаг, "ввод в запуске", пик.ввод)
        print("Пик по этапам, нс", пик.маска, пик.проверка, пик.подтверждение)
        print("Пик по этапам VirtIO, нс", пик.выдача, пик.ожидание, пик.чтение)
        for (имя, ряд) in [("выдача VirtIO", замеры.map(\.выдача)), ("ожидание VirtIO", замеры.map(\.ожидание)),
                           ("чтение маски", замеры.map(\.чтение)), ("до маски", замеры.map(\.маска)), ("проверка", замеры.map(\.проверка)),
                           ("подтверждение", замеры.map(\.подтверждение))] {
            let значения = ряд.sorted()
            print("Этап ввода", имя, "нс p50", значения[(записано - 1) / 2],
                  "p95", значения[(95 * записано - 1) / 100], "max", значения[записано - 1])
        }
    }
}
