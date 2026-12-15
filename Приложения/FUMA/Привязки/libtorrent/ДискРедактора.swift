import CryptoKit
import zlib
import Foundation
import Virtualization

extension CodexCLIContinuation {
    static func исполняемыйФайл(_ путь: String) -> Bool {
        путь.hasPrefix("/") && FileManager.default.isExecutableFile(atPath: путь) &&
            (try? URL(fileURLWithPath: путь).resolvingSymlinksInPath()
                .resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true
    }

    static func подключить(путь: String?, версия: String?, профиль: URL?) -> CodexCLIContinuation? {
        guard let путь, исполняемыйФайл(путь), let версия, let выпуск = Version(rawValue: версия),
              let профиль, (try? профиль.resourceValues(forKeys: [.isRegularFileKey]))?.isRegularFile == true,
              let данные = try? Data(contentsOf: профиль)
        else { return nil }
        let модель = CodexCLIContinuation(executable: URL(fileURLWithPath: путь), catalog: данные, version: выпуск)
        return модель.isCatalogVerified ? модель : nil
    }
}

@available(macOS 27.0, *)
extension ПробаVirtIO.ЛистГостя {
    func совпадаетСодержимое(_ другой: Self) -> Bool {
        номер == другой.номер && текст.utf8.elementsEqual(другой.текст.utf8)
    }
}

@available(macOS 27.0, *)
struct ПодключениеХолста {
    private(set) var модель: CodexCLIContinuation?
    private var ввод = ВводХолста()
    let настроен: Bool

    init(модель: CodexCLIContinuation?, настроен: Bool = true) {
        self.модель = модель
        self.настроен = настроен
    }

    mutating func принять(_ лист: ВводХолста.Лист, свободно: Bool, изЖурнала: Bool = false, сейчас: DispatchTime = .now(),
                          подключить: () -> CodexCLIContinuation?) -> ВводХолста.Лист? {
        // Восстановленный кадр задаёт основу для обоих графов, как первый кадр окна.
        if изЖурнала { ввод = ВводХолста() }
        var индекс = настроен ? 1 : 0
        if let основа = ввод.основа, лист.граница > основа.граница { индекс |= 2 }
        if лист.текст.isEmpty { индекс |= 4 }
        if переподключениеХолста[индекс] == 1 { модель = подключить() }
        guard let запрос = ввод.принять(лист, свободно: свободно, сейчас: сейчас), модель != nil else { return nil }
        return запрос
    }
}

// Первый кадр после запуска задаёт основу. Время поступает от адаптера.
@available(macOS 27.0, *)
struct ВводХолста {
    typealias Лист = ПробаVirtIO.ЛистГостя
    private(set) var основа: Лист?
    private var срок: DispatchTime?

    mutating func принять(_ лист: Лист, свободно: Bool, сейчас: DispatchTime = .now()) -> Лист? {
        var индекс = 0
        if let основа {
            let совпадает = основа.совпадаетСодержимое(лист)
            if лист.граница == основа.граница && совпадает { индекс = 1 }
            if лист.граница > основа.граница { индекс = совпадает ? 3 : 2 }
        }
        if !лист.текст.isEmpty { индекс |= 4 }
        if свободно, let срок, сейчас >= срок { индекс |= 8 }
        if основа.map({ лист.граница > $0.граница }) ?? true { основа = лист }
        switch выборВводаХолста[индекс] {
        case 1: break
        case 2: срок = сейчас + .milliseconds(750)
        case 3:
            срок = nil
            return лист
        default: срок = nil
        }
        return nil
    }
}

// Часы адаптера определяют только наступление срока. Кадр выбирает гость.
struct ТактВидео {
    private var срок: DispatchTime?

    mutating func ожидание(ввод: Bool, сейчас: DispatchTime = .now()) -> DispatchTime {
        if срок == nil { срок = сейчас + .nanoseconds(1_000_000_000 / 12) }
        return ввод ? сейчас : срок ?? сейчас
    }

    mutating func ответ(_ пакет: Data?, завершение: Bool, сейчас: DispatchTime = .now()) -> Data {
        if var пакет, let срок, сейчас < срок {
            пакет[3] = 1
            return пакет
        }
        срок = nil
        if let пакет { return пакет }
        var ответ = Data(count: 512)
        ответ[0] = завершение ? 0 : 255
        return ответ
    }
}

// Среда предоставляет гостю разреженный резерв перед подключением VirtIO.
final class ДискРедактора {
    let устройство: VZVirtioBlockDeviceConfiguration

    // Верхняя граница чтения в секторах. Нулевые страницы внутри не влияют.
    private static func границаЧтения(_ файл: FileHandle, _ размер: UInt64) throws -> UInt64 {
        let нули = [UInt8](repeating: 0, count: 4096)
        var конец = размер
        while конец > 0 {
            let объём = min(конец, 1024 * 1024)
            конец -= объём
            try файл.seek(toOffset: конец)
            guard let блок = try файл.read(upToCount: Int(объём)), блок.count == объём else {
                throw CocoaError(.fileReadCorruptFile)
            }
            let позиция: Int? = блок.withUnsafeBytes { байты in
                for i in stride(from: блок.count - 4096, through: 0, by: -4096) {
                    if memcmp(байты.baseAddress!.advanced(by: i), нули, 4096) != 0 { return i }
                }
                return nil
            }
            if let позиция { return (конец + UInt64(позиция) + 4096) / 512 }
        }
        throw CocoaError(.fileReadCorruptFile)
    }

    // Для нового образа FUMOS раздел ввода начинается после резерва листов.
    static var разделВвода: UInt64 { 4096 + выдачаРедактора[1] }
    private static let формат = Data("FUMOSIN1".utf8)

    // Только явное создание из начальной страницы. Существующий диск не заменяем.
    static func создатьЕдиный(_ путь: URL, основа: Data) throws {
        guard путь.pathExtension == "fumdisk", основа.count == 4096 else {
            throw CocoaError(.fileWriteInvalidFileName)
        }
        let временный = путь.deletingLastPathComponent().appendingPathComponent(".fum-" + UUID().uuidString)
        let fd = open(временный.path, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o600)
        guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        var готов = false
        defer { if !готов { unlink(временный.path) } }
        try файл.write(contentsOf: основа)
        try добавитьРаздел(файл)
        try файл.synchronize()
        try файл.close()
        guard renamex_np(временный.path, путь.path, UInt32(RENAME_EXCL)) == 0 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        готов = true
    }

    fileprivate static func добавитьРаздел(_ файл: FileHandle) throws {
        let длина = try файл.seekToEnd()
        guard длина >= 4096, длина % 4096 == 0, длина <= UInt64(Int64.max) - 8192 else {
            throw CocoaError(.fileReadCorruptFile)
        }
        var страница = формат + Data(UUID().uuidString.utf8)
        страница.count = 4064
        страница.append(contentsOf: SHA256.hash(data: страница))
        let начало = max(разделВвода, длина)
        try файл.seek(toOffset: начало)
        try файл.write(contentsOf: страница)
        try файл.truncate(atOffset: начало + 8192)
    }

    static func опора(_ файл: FileHandle) throws -> Data {
        let размер = try файл.seekToEnd()
        guard размер >= 3 * 4096, размер % 4096 == 0 else { throw CocoaError(.fileReadCorruptFile) }
        // Последняя страница принадлежит журналу. Граница листов не зависит от версии графа.
        var конец = размер - 4096
        while конец > 4096 {
            let объём = Int(min(конец - 4096, 1 << 20))
            конец -= UInt64(объём)
            try файл.seek(toOffset: конец)
            guard let блок = try файл.read(upToCount: объём), блок.count == объём else {
                throw CocoaError(.fileReadCorruptFile)
            }
            for i in stride(from: объём - 4096, through: 0, by: -4096) {
                guard блок[i..<(i + 8)].elementsEqual(формат) else { continue }
                let страница = блок[i..<(i + 4096)]
                guard Data(SHA256.hash(data: страница.prefix(4064))) == страница.suffix(32)
                else { throw CocoaError(.fileReadCorruptFile) }
                try файл.seek(toOffset: конец + UInt64(i + 4096))
                return Data(страница.suffix(32))
            }
        }
        throw CocoaError(.fileReadCorruptFile)
    }

    enum ЭтапЗамены { case подготовка(URL), до, после }

    // Повторная попытка под блокировками диска и каталога занимает тот же путь.
    private static let меткаРоста = "org.fum-lab.fumos.growth-v1"

    private static func ключФайла(_ fd: Int32) throws -> String {
        var файл = stat()
        guard fstat(fd, &файл) == 0, файл.st_mode & S_IFMT == S_IFREG,
              файл.st_nlink == 1, файл.st_uid == geteuid(), файл.st_mode & 0o077 == 0
        else { throw CocoaError(.fileWriteFileExists) }
        return "\(файл.st_dev)-\(файл.st_ino)-\(файл.st_birthtimespec.tv_sec)-\(файл.st_birthtimespec.tv_nsec)"
    }

    private static func освободитьКопию(_ путь: URL, источник: String) throws {
        let fd = open(путь.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
        if fd < 0 && errno == ENOENT { return }
        guard fd >= 0 else { throw CocoaError(.fileWriteFileExists) }
        defer { close(fd) }
        let ключ = try ключФайла(fd)
        let ожидается = Data((источник + "/" + ключ).utf8)
        var метка = Data(count: ожидается.count)
        let размер = метка.withUnsafeMutableBytes {
            fgetxattr(fd, меткаРоста, $0.baseAddress, $0.count, 0, 0)
        }
        var имя = stat(), открыт = stat()
        guard размер == ожидается.count, метка == ожидается,
              lstat(путь.path, &имя) == 0, fstat(fd, &открыт) == 0,
              имя.st_dev == открыт.st_dev, имя.st_ino == открыт.st_ino, имя.st_nlink == 1,
              unlink(путь.path) == 0 else { throw CocoaError(.fileWriteFileExists) }
    }

    private static func расширить(_ путь: URL, _ файл: FileHandle, _ начало: UInt64, _ новое: UInt64,
                                  подготовленная: ОчередьВвода?, наблюдать: (ЭтапЗамены) -> Void) throws {
        // Проверка цепочки также удерживает блокировку каталога до замены.
        let очередь = try подготовленная ?? ОчередьВвода(диск: путь, создать: false, единый: true)
        defer { withExtendedLifetime(очередь) {} }
        let конец = try файл.seekToEnd()
        guard конец - начало <= UInt64(Int64.max) - новое else { throw CocoaError(.fileWriteOutOfSpace) }
        let источник = try ключФайла(файл.fileDescriptor)
        let копия = путь.deletingLastPathComponent().appendingPathComponent(".fum-growth-" + источник)
        try освободитьКопию(копия, источник: источник)
        // До установки метки сбой не должен занимать рабочее имя в каталоге сеанса.
        let каталог = try FileManager.default.url(for: .itemReplacementDirectory,
                                                  in: .userDomainMask, appropriateFor: путь, create: true)
        let подготовка = каталог.appendingPathComponent("growth.fumdisk")
        defer {
            unlink(подготовка.path)
            rmdir(каталог.path)
        }
        try FileManager.default.copyItem(at: путь, to: подготовка)
        наблюдать(.подготовка(подготовка))
        let выход = try FileHandle(forUpdating: подготовка)
        let ключ = try ключФайла(выход.fileDescriptor)
        let метка = Data((источник + "/" + ключ).utf8)
        let код = метка.withUnsafeBytes {
            fsetxattr(выход.fileDescriptor, меткаРоста, $0.baseAddress, $0.count, 0, 0)
        }
        guard код == 0 else { throw CocoaError(.fileWriteUnknown) }
        guard renamex_np(подготовка.path, копия.path, UInt32(RENAME_EXCL)) == 0 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        var готов = false
        defer { if !готов { unlink(копия.path) } }
        try выход.truncate(atOffset: начало)
        try выход.seek(toOffset: новое)
        try файл.seek(toOffset: начало)
        var остаток = конец - начало
        while остаток > 0 {
            let n = Int(min(остаток, 1 << 20))
            guard let блок = try файл.read(upToCount: n), блок.count == n else {
                throw CocoaError(.fileReadCorruptFile)
            }
            try выход.write(contentsOf: блок)
            остаток -= UInt64(n)
        }
        try очередь.дополнитьКопию(выход, сдвиг: новое - начало)
        try выход.synchronize()
        try очередь.проверитьРост(файл, выход, начало: начало, новое: новое, конец: конец)
        try выход.close()
        наблюдать(.до)
        guard rename(копия.path, путь.path) == 0 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        наблюдать(.после)
        готов = true
    }

    static func подключитьОкно(_ путь: URL) throws -> (ДискРедактора, ОчередьВвода) {
        var очередь: ОчередьВвода?
        let диск = try ДискРедактора(путь, единый: true, окно: true, очередь: &очередь, наблюдать: { _ in })
        // После расширения прежний дескриптор относится к заменённому файлу.
        var ввод = try очередь ?? ОчередьВвода(диск: путь, создать: false, единый: true)
        ввод.начатьСеансОкна()
        return (диск, ввод)
    }

    convenience init(_ путь: URL, единый: Bool = false, наблюдать: (ЭтапЗамены) -> Void = { _ in }) throws {
        var очередь: ОчередьВвода?
        try self.init(путь, единый: единый, окно: false, очередь: &очередь, наблюдать: наблюдать)
    }

    private init(_ путь: URL, единый: Bool, окно: Bool, очередь: inout ОчередьВвода?,
                 наблюдать: (ЭтапЗамены) -> Void) throws {
        guard единый == (путь.pathExtension == "fumdisk") else { throw CocoaError(.fileReadCorruptFile) }
        let номер = open(путь.path, O_RDWR | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
        guard номер >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let файл = FileHandle(fileDescriptor: номер, closeOnDealloc: true)
        var сведения = stat()
        guard fstat(номер, &сведения) == 0, сведения.st_mode & S_IFMT == S_IFREG,
              сведения.st_nlink == 1, сведения.st_size >= 4096, сведения.st_size % 4096 == 0
        else { throw CocoaError(.fileReadCorruptFile) }
        var размер = UInt64(сведения.st_size)
        if единый {
            guard !FileManager.default.fileExists(atPath: путь.appendingPathExtension("input").path)
            else { throw CocoaError(.fileReadCorruptFile) }
            _ = try Self.опора(файл)
            размер = try файл.offset() - 4096
        }
        if окно { очередь = try ОчередьВвода.подготовитьОкно(путь, блокировка: файл) }
        let предел = try Self.границаЧтения(файл, размер)
        let длина = min(Int(размер), 8192)
        try файл.seek(toOffset: размер - UInt64(длина))
        guard let конец = try файл.read(upToCount: длина), конец.count == длина else {
            throw CocoaError(.fileReadCorruptFile)
        }
        // Резерв пополняется при подключении. Пустая область не требует записи нулей.
        let резерв = выдачаРедактора[1]
        var индекс = размер < резерв ? 1 : 0
        if размер >= резерв {
            try файл.seek(toOffset: размер - резерв / 2)
            guard let граница = try файл.read(upToCount: 512), граница.count == 512 else {
                throw CocoaError(.fileReadCorruptFile)
            }
            if граница.contains(where: { $0 != 0 }) { индекс |= 2 }
        }
        let хвост = Data(конец.suffix(512))
        let полный = хвост.contains(where: { $0 != 0 })
        if полный && !хвост[8..<16].contains(where: { $0 != 0 }) { throw CocoaError(.fileReadCorruptFile) }
        if конец.contains(where: { $0 != 0 }) { индекс |= 4 }
        let итог = размер + выдачаРедактора[индекс]
        guard итог <= Int64.max else { throw CocoaError(.fileReadTooLarge) }
        if единый && итог > размер {
            try Self.расширить(путь, файл, размер, итог, подготовленная: очередь, наблюдать: наблюдать)
            очередь = nil
        } else if итог > размер {
            try файл.truncate(atOffset: итог)
            try файл.synchronize()
        }
        try файл.close()
        let диск = try VZDiskImageStorageDeviceAttachment(url: путь, readOnly: false,
            cachingMode: .automatic, synchronizationMode: .full)
        устройство = VZVirtioBlockDeviceConfiguration(attachment: диск)
        устройство.blockDeviceIdentifier = String(format: "FUM1%016llx", предел)
    }
}

// Транспорт окна держит единственное отправленное событие до подтверждения пары.
struct ОчередьВвода {
    private var записи = ArraySlice<Data>()
    private var граница: UInt64?
    private var ожидается = false
    private var выданоВГруппе = 1
    private var естьОпора = false
    private var расчётнаяГраница = false
    var пуста: Bool { записи.isEmpty }

    private var журнал: FileHandle?
#if FUMA_DISK_PROFILE
    private(set) var чтенийЖурнала = 0
    var пробаЗапроса: (вызов: String, полный: Bool)?
#endif
    private var смещение: UInt64 = 0
    private var единыйДиск: URL?
    private var владелец: FileHandle?
    private var цепь = Data()
    private var основа = Data()
    private var началоРешения = Data()
    private var дополнитьЗапись: (позиция: UInt64, блок: Data)?
    private var восстановить = false
    private var принятоРанее: UInt64 = 0
    private(set) var сбой = false

    init() {}

    // Снимок остановленной VM. Последняя страница связывает диск и очередь.
    static func сохранитьОбраз(остановленныйДиск диск: URL, в цель: URL) throws {
        let номер = open(диск.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
        guard номер >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let вход = FileHandle(fileDescriptor: номер, closeOnDealloc: true)
        let очередь = try ОчередьВвода(диск: диск, создать: false)
        defer { withExtendedLifetime(очередь) {} }
        let длина = try вход.seekToEnd()
        guard длина > 0, длина % 4096 == 0, очередь.началоРешения.isEmpty else {
            throw CocoaError(.fileReadCorruptFile)
        }
        try вход.seek(toOffset: 0)
        let путь = цель.deletingLastPathComponent().appendingPathComponent(".fum-" + UUID().uuidString)
        let fd = open(путь.path, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o600)
        guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let выход = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        var готов = false
        defer { if !готов { unlink(путь.path) } }
        var хеш = SHA256()
        try перенести(длина, вход, выход, &хеш)
        var лист = Data()
        var позиция: UInt8 = 0
        for запись in очередь.записи {
            лист.append(запись)
            позиция = следующаяПозицияВвода[Int(позиция)]
            if позиция == 0 {
                хеш.update(data: лист)
                try выход.write(contentsOf: лист)
                лист.removeAll(keepingCapacity: true)
            }
        }
        if !лист.isEmpty {
            лист.count = 4096
            хеш.update(data: лист)
            try выход.write(contentsOf: лист)
        }
        let сектор = очередь.ожидается ? очередь.граница ?? 0 : 0
        let принято = очередь.ожидается ? очередь.принятоРанее : 0
        var корень = Data("FUMOSQ01".utf8)
        for число in [длина, UInt64(очередь.записи.count), сектор, принято] {
            корень.append(withUnsafeBytes(of: число.littleEndian) { Data($0) })
        }
        корень.count = 4096 - 32
        хеш.update(data: корень)
        корень.append(contentsOf: хеш.finalize())
        try выход.write(contentsOf: корень)
        try выход.synchronize()
        try выход.close()
        if renamex_np(путь.path, цель.path, UInt32(RENAME_EXCL)) != 0 {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        готов = true
    }

    private static func перенести(_ размер: UInt64, _ вход: FileHandle, _ выход: FileHandle,
                                  _ хеш: inout SHA256) throws {
        let нули = [UInt8](repeating: 0, count: 4096)
        var осталось = размер
        while осталось > 0 {
            let объём = Int(min(осталось, 1 << 20))
            guard let блок = try вход.read(upToCount: объём), блок.count == объём else {
                throw CocoaError(.fileReadCorruptFile)
            }
            хеш.update(data: блок)
            // Хеш покрывает и нулевые страницы. На SSD пишем только непустые серии.
            var начало: Int?
            for i in stride(from: 0, through: объём, by: 4096) {
                let пусто = i == объём || блок.withUnsafeBytes {
                    memcmp($0.baseAddress!.advanced(by: i), нули, 4096) == 0
                }
                if пусто, let от = начало {
                    try выход.seek(toOffset: размер - осталось + UInt64(от))
                    try выход.write(contentsOf: блок[от..<i])
                    начало = nil
                } else if !пусто && начало == nil {
                    начало = i
                }
            }
            осталось -= UInt64(объём)
        }
        try выход.truncate(atOffset: размер)
        try выход.seek(toOffset: размер)
    }

    static func восстановитьОбраз(_ образ: URL, каталог: URL) throws -> URL {
        let вход = try FileHandle(forReadingFrom: образ)
        let размер = try вход.seekToEnd()
        let ошибка = CocoaError(.fileReadCorruptFile)
        guard размер >= 8192, размер % 4096 == 0 else { throw ошибка }
        try вход.seek(toOffset: размер - 4096)
        guard let корень = try вход.read(upToCount: 4096), корень.count == 4096,
              корень.prefix(8) == Data("FUMOSQ01".utf8),
              корень[40..<4064].allSatisfy({ $0 == 0 }) else { throw ошибка }
        func поле(_ i: Int) -> UInt64 {
            корень.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(fromByteOffset: i, as: UInt64.self)) }
        }
        let длина = поле(8), число = поле(16), сектор = поле(24), принято = поле(32)
        guard длина >= 4096, длина % 4096 == 0, длина <= размер - 4096,
              число <= размер / 16, (число + 255) / 256 == (размер - длина - 4096) / 4096,
              сектор == 0 ? принято == 0 : (число > 0 && сектор <= длина / 512) else { throw ошибка }
        try вход.seek(toOffset: 0)
        return try опубликовать(каталог) { копия in
            let fd = open(копия.path, O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, 0o600)
            guard fd >= 0 else { throw CocoaError(.fileWriteUnknown) }
            let выход = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
            var хеш = SHA256()
            try перенести(длина, вход, выход, &хеш)
            try выход.synchronize()
            try выход.close()
            var очередь = ОчередьВвода()
            var остаток = число
            while остаток > 0 {
                guard let лист = try вход.read(upToCount: 4096), лист.count == 4096 else { throw ошибка }
                хеш.update(data: лист)
                let n = Int(min(остаток, 256))
                guard лист.dropFirst(n * 16).allSatisfy({ $0 == 0 }) else { throw ошибка }
                for i in 0..<n { очередь.записи.append(Data(лист[(16*i)..<(16*i+16)])) }
                остаток -= UInt64(n)
            }
            хеш.update(data: корень.prefix(4064))
            guard Data(хеш.finalize()) == корень.suffix(32) else { throw ошибка }
            if сектор != 0 {
                guard очередь.подтвердить(сектор, принято: принято), очередь.передать() != nil else { throw ошибка }
            }
            return очередь
        }
    }


    // До отдельной очереди окно сохраняло отчёты и последовательные снимки
    // одного листа. Сектор 0 остаётся историей, ввод заново не отправляем.
    private static func прежняяСтраница(_ данные: Data, основа: Data) -> Bool {
        guard данные.count == 4096, данные.prefix(8) == Data("FUMAINP2".utf8),
              данные[512..<1024] == основа[512..<1024] else { return false }
        func число(_ i: Int) -> UInt64 {
            данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(fromByteOffset: i, as: UInt64.self)) }
        }
        let отчёты = число(8)
        guard (1...30).contains(отчёты),
              данные[(16 + 16 * Int(отчёты))..<512].allSatisfy({ $0 == 0 }) else { return false }
        var конец = false
        for i in stride(from: 1024, to: 4096, by: 512) {
            if данные[i..<(i + 512)].allSatisfy({ $0 == 0 }) {
                if i == 1024 { return false }
                конец = true
                continue
            }
            let n = Int(данные[i + 24])
            guard !конец, n <= 60, данные[i..<(i + 24)] == основа[512..<536],
                  let строка = String(bytes: данные[(i + 25)..<(i + 25 + n)], encoding: .utf8),
                  данные[(i + 25 + n)..<(i + 468)].allSatisfy({ $0 == 0 }),
                  данные[(i + 469)..<(i + 512)].allSatisfy({ $0 == 0 }) else { return false }
            let позиция = Int(данные[i + 468])
            guard позиция > 0, позиция <= n + 1,
                  String(bytes: строка.utf8.prefix(позиция - 1), encoding: .utf8) != nil else { return false }
        }
        return true
    }

    static func дискОкна(_ каталог: URL, ресурсы: URL, хранилище: URL? = nil) throws -> URL {
        let местный = каталог.appendingPathComponent("FUMOS")
        let сеанс = хранилище ?? местный
        let диск = сеанс.appendingPathComponent("live.fumdisk")
        let прежний = каталог.appendingPathComponent("live.raw")
        func есть(_ путь: URL, тип: mode_t) throws -> Bool {
            var сведения = stat()
            if lstat(путь.path, &сведения) != 0 {
                if errno == ENOENT { return false }
                throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
            }
            guard сведения.st_mode & S_IFMT == тип, сведения.st_uid == geteuid() else {
                throw CocoaError(.fileReadCorruptFile)
            }
            return true
        }
        // Каталог публикуется целиком. Его наличие исключает возврат к старой паре.
        if try есть(сеанс, тип: S_IFDIR) {
            guard try есть(диск, тип: S_IFREG) else { throw CocoaError(.fileReadCorruptFile) }
            return диск
        }
        if хранилище != nil, try есть(местный, тип: S_IFDIR) {
            let исходный = местный.appendingPathComponent("live.fumdisk")
            guard try есть(исходный, тип: S_IFREG) else { throw CocoaError(.fileReadCorruptFile) }
            let fd = open(исходный.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
            guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
            defer { close(fd) }
            let источник = try ОчередьВвода(диск: исходный, создать: false, единый: true)
            defer { withExtendedLifetime(источник) {} }
            return try создатьКаталог(сеанс, единый: true) { копия in
                try FileManager.default.copyItem(at: исходный, to: копия)
                let файл = try FileHandle(forUpdating: копия)
                try источник.дополнитьКопию(файл)
                try файл.synchronize()
                try файл.close()
                let чтение = try ОчередьВвода(диск: копия, создать: false, единый: true)
                guard чтение.цепь == источник.цепь, чтение.смещение == источник.смещение,
                      чтение.записи == источник.записи else { throw CocoaError(.fileReadCorruptFile) }
                try источник.проверитьПереносГруппы(чтение)
            }
        }
        let естьДиск = try есть(прежний, тип: S_IFREG)
        if try есть(прежний.appendingPathExtension("input"), тип: S_IFREG) {
            guard естьДиск else { throw CocoaError(.fileReadCorruptFile) }
            return try снимок(остановленныйДиск: прежний, каталог: сеанс, единый: true)
        }
        let основа = try Data(contentsOf: ресурсы.appendingPathComponent("Resources/seed.raw"))
        guard основа.count == 4096 else { throw CocoaError(.fileReadCorruptFile) }
        var страница = основа
        var блокировка: FileHandle?
        defer { try? блокировка?.close() }
        if естьДиск {
            let fd = open(прежний.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
            guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
            let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
            блокировка = файл
            guard let исходная = try файл.read(upToCount: 4097),
                  исходная == основа || прежняяСтраница(исходная, основа: основа)
            else { throw CocoaError(.fileReadCorruptFile) }
            страница = исходная
        }
        return try опубликовать(сеанс, единый: true) { копия in
            try страница.write(to: копия, options: .withoutOverwriting)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: копия.path)
            return ОчередьВвода()
        }
    }

    // Вызывать после остановки VM. Публикуем каталог одной операцией.
    static func снимок(остановленныйДиск диск: URL, каталог: URL, единый: Bool = false) throws -> URL {
        let номер = open(диск.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
        guard номер >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        defer { close(номер) }
        let источник = try ОчередьВвода(диск: диск, создать: false)
        defer { withExtendedLifetime(источник) {} }
        guard источник.началоРешения.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
        return try опубликовать(каталог, единый: единый) { копия in
            try FileManager.default.copyItem(at: диск, to: копия)
            let файл = try FileHandle(forUpdating: копия)
            try файл.synchronize()
            try файл.close()
            return источник
        }
    }

    private static func опубликовать(_ каталог: URL, единый: Bool = false, подготовить: (URL) throws -> ОчередьВвода) throws -> URL {
        try создатьКаталог(каталог, единый: единый) { копия in
            let источник = try подготовить(копия)
            if единый {
                let файл = try FileHandle(forUpdating: копия)
                try ДискРедактора.добавитьРаздел(файл)
                try файл.synchronize()
                try файл.close()
            }
            var новая = try ОчередьВвода(диск: копия, единый: единый)
            var остаток = источник.записи
            while !остаток.isEmpty {
                let группа = Array(остаток.prefix(единый ? 4 : 1))
                guard новая.добавитьГруппу(группа) else { throw CocoaError(.fileWriteUnknown) }
                остаток = остаток.dropFirst(группа.count)
            }
            if источник.ожидается {
                guard let сектор = источник.граница,
                      новая.подтвердить(сектор, принято: источник.принятоРанее),
                      новая.передать() == источник.записи.first else { throw CocoaError(.fileWriteUnknown) }
            }
            try новая.журнал?.synchronize()
            try новая.журнал?.close()
            try новая.владелец?.close()
            let проверка = try ОчередьВвода(диск: копия, создать: false, единый: единый)
            guard проверка.записи == источник.записи, проверка.ожидается == источник.ожидается,
                  проверка.граница == источник.граница,
                  !источник.ожидается || проверка.принятоРанее == источник.принятоРанее
            else { throw CocoaError(.fileReadCorruptFile) }
        }
    }

    private static func создатьКаталог(_ каталог: URL, единый: Bool, заполнить: (URL) throws -> Void) throws -> URL {
        let временный = каталог.deletingLastPathComponent().appendingPathComponent(".fum-" + UUID().uuidString)
        let менеджер = FileManager.default
        try менеджер.createDirectory(at: временный, withIntermediateDirectories: false,
                                    attributes: [.posixPermissions: 0o700])
        var опубликовано = false
        defer { if !опубликовано { try? менеджер.removeItem(at: временный) } }
        let имя = единый ? "live.fumdisk" : "live.raw"
        let копия = временный.appendingPathComponent(имя)
        try заполнить(копия)
        guard renamex_np(временный.path, каталог.path, UInt32(RENAME_EXCL)) == 0 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        опубликовано = true
        return каталог.appendingPathComponent(имя)
    }

    // Отметка последнего намерения или принятого в единый диск события.
    private static let отметка = "org.fum-lab.fumos.input-intent-v1"
    private static func прочитатьОтметку(_ fd: Int32) throws -> (конец: UInt64, сумма: Data, событие: Data?)? {
        var блок = Data(count: 56)
        let n = блок.withUnsafeMutableBytes {
            fgetxattr(fd, отметка, $0.baseAddress, $0.count, 0, 0)
        }
        if n == -1 && (errno == ENOATTR || errno == ENOTSUP) { return nil }
        guard n == 40 || n == 56 else { throw CocoaError(.fileReadCorruptFile) }
        let конец = блок.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(as: UInt64.self)) }
        guard конец > 0, конец % 49 == 0 else { throw CocoaError(.fileReadCorruptFile) }
        return (конец, Data(блок[8..<40]), n == 56 ? Data(блок[40..<56]) : nil)
    }

    enum ИсторияВызова: Equatable {
        case отсутствует
        case подготовлен(ModelStepRequest)
        case исходНеизвестен(ModelStepRequest)
        case завершён(ModelStepRequest, ModelStepResponse)

        private var код: Int {
            switch self {
            case .отсутствует: 0
            case .подготовлен: 1
            case .исходНеизвестен: 2
            case .завершён: 3
            }
        }

        enum Событие {
            case другойВызов, запрос(ModelStepRequest), запуск, ответ(ModelStepResponse)

            var код: Int {
                switch self {
                case .другойВызов: 0
                case .запрос: 1
                case .запуск: 2
                case .ответ: 3
                }
            }
        }

        mutating func принять(_ событие: Событие) throws {
            let результат = историяВнешнегоВызова[код * 4 + событие.код]
            switch (результат, событие) {
            case (_, .другойВызов) where Int(результат) == код: return
            case (1, .запрос(let запрос)): self = .подготовлен(запрос)
            case (2, .запуск):
                guard case .подготовлен(let запрос) = self else { throw CocoaError(.fileReadCorruptFile) }
                self = .исходНеизвестен(запрос)
            case (3, .ответ(let ответ)):
                guard case .исходНеизвестен(let запрос) = self else { throw CocoaError(.fileReadCorruptFile) }
                self = .завершён(запрос, ответ)
            default: throw CocoaError(.fileReadCorruptFile)
            }
        }
    }

    private var найденныйВызов = ИсторияВызова.отсутствует

    private var обрывПакета: (версия: Data, сумма: Data?)?

    var версияЖурнала: Data? {
        guard единыйДиск != nil, журнал != nil, !сбой, началоРешения.isEmpty else { return nil }
        return обрывПакета?.версия ?? цепь
    }

    // Читаем остановленный сеанс до конца, включая проверку цепочки после ответа.
    static func история(диск: URL, вызов: String, версия: Data? = nil) throws -> ИсторияВызова {
        try Self(диск: диск, создать: false, единый: true, поиск: вызов, версия: версия).найденныйВызов
    }

    init(диск: URL, создать: Bool = true, единый: Bool = false) throws {
        try self.init(диск: диск, создать: создать, единый: единый, поиск: nil)
    }

    func история(вызов: String, версия: Data? = nil) throws -> ИсторияВызова {
        guard let диск = единыйДиск, let владелец, let журнал else {
            throw CocoaError(.fileReadNoSuchFile)
        }
        return try withExtendedLifetime(владелец) {
            try Self(диск: диск, создать: false, единый: true, поиск: вызов, версия: версия,
                     писатель: журнал).найденныйВызов
        }
    }

    private init(диск: URL, создать: Bool, единый: Bool, поиск: String?, версия: Data? = nil, писатель: FileHandle? = nil, зеркало: Bool = false, блокировка: FileHandle? = nil) throws {
        guard единый == (диск.pathExtension == "fumdisk") else { throw CocoaError(.fileReadCorruptFile) }
        var образ = stat()
        guard lstat(диск.path, &образ) == 0, образ.st_mode & S_IFMT == S_IFREG else {
            throw CocoaError(.fileReadCorruptFile)
        }
        основа = Data("FUMQ1/\(образ.st_dev)/\(образ.st_ino)/\(образ.st_birthtimespec.tv_sec)/\(образ.st_birthtimespec.tv_nsec)".utf8)
        цепь = основа
        if единый && писатель == nil {
            // VZ самостоятельно блокирует образ. Писатель очереди занимает каталог сеанса.
            let каталог = open(диск.deletingLastPathComponent().path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK | O_CLOEXEC)
            guard каталог >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
            владелец = FileHandle(fileDescriptor: каталог, closeOnDealloc: true)
        }
        let путь = единый ? диск : диск.appendingPathExtension("input")
        let fd = open(путь.path, (поиск == nil ? O_RDWR : O_RDONLY) | (создать && !единый ? O_CREAT : 0) | O_NOFOLLOW | (единый && (!зеркало || блокировка != nil) ? 0 : O_EXLOCK) | O_NONBLOCK | O_CLOEXEC, 0o600)
        guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        var сведения = stat()
        guard fstat(fd, &сведения) == 0, сведения.st_mode & S_IFMT == S_IFREG,
              сведения.st_nlink == 1, сведения.st_uid == geteuid(), сведения.st_mode & 0o077 == 0
        else { throw CocoaError(.fileReadCorruptFile) }
        if let блокировка {
            var занят = stat()
            guard fstat(блокировка.fileDescriptor, &занят) == 0,
                  занят.st_dev == сведения.st_dev, занят.st_ino == сведения.st_ino
            else { throw CocoaError(.fileReadCorruptFile) }
        }
        if единый {
            if let писатель {
                var открыт = stat()
                guard поиск != nil, fstat(писатель.fileDescriptor, &открыт) == 0,
                      открыт.st_dev == сведения.st_dev, открыт.st_ino == сведения.st_ino
                else { throw CocoaError(.fileReadCorruptFile) }
            }
            единыйДиск = диск
            основа = try ДискРедактора.опора(файл)
            цепь = основа
            смещение = try файл.offset()
        }
        let отметка = try Self.прочитатьОтметку(fd)
        guard сведения.st_size >= 0, UInt64(сведения.st_size) >= смещение,
              (отметка?.конец ?? 0) <= UInt64(сведения.st_size) - смещение else {
            throw CocoaError(.fileReadCorruptFile)
        }
        var конец: UInt64 = 0
        var намерение: Data?
        var началоПакета: (конец: UInt64, версия: Data)?
        var части = Data()
        var резервКлавиши: Data?
        // Сохраняем результат только на границе пакета. Остальной журнал тоже проверяем.
        var срез: ИсторияВызова? = версия == основа ? .отсутствует : nil
        var выбран = false
        var толькоНулевойХвост = false
        // До первой отметки опорой служит проверенный заголовок единого диска.
        var послеОтметки = отметка?.конец ?? 0
        var оборванЗаголовок = false
        // Граница чтения фиксируется при открытии. Конец принятого префикса
        // ведём отдельно от позиции дескриптора, опережающей разбор.
        var буфер = Data()
        var позиция = 0
        var осталось = UInt64(сведения.st_size) - смещение
        while позиция < буфер.count || осталось > 0 {
            if позиция == буфер.count {
                let объём = Int(min(осталось, 256 * 49))
                guard let порция = try файл.read(upToCount: объём), порция.count == объём
                else { throw CocoaError(.fileReadCorruptFile) }
#if FUMA_DISK_PROFILE
                чтенийЖурнала += 1
#endif
                буфер = порция
                позиция = 0
                осталось -= UInt64(объём)
            }
            let крайБлока = min(позиция + 49, буфер.count)
            var блок = Data(буфер[позиция..<крайБлока])
            позиция = крайБлока
            guard !толькоНулевойХвост || блок.first == 0 else { throw CocoaError(.fileReadCorruptFile) }
            guard !оборванЗаголовок || блок.first == 0 || блок.first == 12 else { throw CocoaError(.fileReadCorruptFile) }
            let метка = отметка?.конец == конец + 49 ? отметка?.событие : nil
            if let событие = резервКлавиши ?? метка {
                let запись = Data([1]) + событие
                let хеш = Data(SHA256.hash(data: цепь + запись))
                let полная = запись + хеш
                guard единый, блок.count == 49,
                      метка == nil || (метка == событие && хеш == отметка?.сумма) else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                if блок != полная {
                    // Допускается только потеря хвоста, включая обрыв самого восстановления.
                    let длина = блок.lastIndex(where: { $0 != 0 }).map { $0 + 1 } ?? 0
                    guard блок.prefix(длина) == полная.prefix(длина) else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    guard дополнитьЗапись == nil else { throw CocoaError(.fileReadCorruptFile) }
                    дополнитьЗапись = (смещение + конец, полная)
                    блок = полная
                }
            }
            резервКлавиши = nil
            // Префикс запуска запрещает повтор. Без префикса нужна отметка
            // именно этого блока, её сумму проверяем до перехода в состояние запуска.
            if единый, блок.count == 49, let отметка, let входХолста,
               (отметка.конец == конец && блок[0] == 10) ||
               (отметка.конец == конец + 49 && (блок[0] == 10 || блок[0] == 0)) {
                let запуск = Data([10]) + Data(SHA256.hash(data: входХолста).prefix(16))
                let полная = запуск + Data(SHA256.hash(data: цепь + запуск))
                if блок != полная {
                    let длина = блок.lastIndex(where: { $0 != 0 }).map { $0 + 1 } ?? 0
                    guard дополнитьЗапись == nil, полная.starts(with: блок.prefix(длина))
                    else { throw CocoaError(.fileReadCorruptFile) }
                    дополнитьЗапись = (смещение + конец + UInt64(длина), Data(полная.dropFirst(длина)))
                    толькоНулевойХвост = true
                    блок = полная
                }
            }
            if единый && блок.first == 0 {
                let остаток = UInt64(сведения.st_size) - смещение - конец
                // Запись резервирует страницы сразу для всего пакета. В предел входят
                // фрагменты, завершение пакета, отмена предыдущего и выравнивание.
                let блоков = (ModelStepJSON.maximumEnvelopeBytes + 15) / 16 + 2
                guard остаток <= UInt64(блоков * 49 + 4095),
                      остаток <= 4096 || отметка != nil || конец == 0 || началоПакета?.конец == 0 && (!части.isEmpty || обрывПакета != nil),
                      блок.allSatisfy({ $0 == 0 }), (отметка?.конец ?? 0) <= конец
                else { throw CocoaError(.fileReadCorruptFile) }
                let хвост = буфер.dropFirst(позиция)
                guard остаток == UInt64(блок.count + хвост.count) + осталось,
                      хвост.allSatisfy({ $0 == 0 }) else { throw CocoaError(.fileReadCorruptFile) }
                var проверить = осталось
                while проверить > 0 {
                    let объём = Int(min(проверить, 65536))
                    guard let часть = try файл.read(upToCount: объём), часть.count == объём,
                          часть.allSatisfy({ $0 == 0 }) else { throw CocoaError(.fileReadCorruptFile) }
#if FUMA_DISK_PROFILE
                    чтенийЖурнала += 1
#endif
                    проверить -= UInt64(объём)
                }
                try файл.seek(toOffset: смещение + конец)
                break
            }
            if блок.count < 49 {
                guard !единый else { throw CocoaError(.fileReadCorruptFile) }
                // Префикс сам по себе не разрешает повтор или снятие события.
                guard ожидается, блок[0] == 4 || (блок[0] == 3 && записи.count > 1)
                else { throw CocoaError(.fileReadCorruptFile) }
                let часть = Data([блок[0]] + Array(repeating: UInt8(0), count: 16))
                let полная = часть + Data(SHA256.hash(data: цепь + часть))
                guard полная.starts(with: блок),
                      try файл.offset() == UInt64(сведения.st_size) else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                началоРешения = блок
                break
            }
            обрывПакета = nil
            if блок[0] == 12 {
                guard единый, !части.isEmpty, let началоПакета else { throw CocoaError(.fileReadCorruptFile) }
                let отмена = Data([12]) + Data(SHA256.hash(data: части).prefix(16))
                let полная = отмена + Data(SHA256.hash(data: цепь + отмена))
                if блок != полная {
                    // Отмена однозначно выводится из предшествующих байтов.
                    guard let край = блок.lastIndex(where: { $0 != 0 }), край < 48,
                          полная.starts(with: блок.prefix(край + 1)), дополнитьЗапись == nil,
                          послеОтметки == началоПакета.конец, !ожидается
                    else { throw CocoaError(.fileReadCorruptFile) }
                    дополнитьЗапись = (смещение + конец + UInt64(край + 1), Data(полная.dropFirst(край + 1)))
                    толькоНулевойХвост = true
                }
                // Пока нет следующего события, видна версия до отменённого пакета.
                обрывПакета = (началоПакета.версия, nil)
                цепь = Data(полная.suffix(32))
                конец += 49
                guard отметка?.конец != конец else { throw CocoaError(.fileReadCorruptFile) }
                части = Data()
                оборванЗаголовок = false
                continue
            }
            let сумма = Data(SHA256.hash(data: цепь + блок.prefix(17)))
            if (блок[0] == 8 || блок[0] == 11), сумма != блок.suffix(32) {
                // Проверяем сохранившийся префикс по конверту. Дописывание
                // контрольной суммы здесь превратило бы обрыв в публикацию.
                guard единый, let последний = части.lastIndex(where: { $0 != 0 }),
                      части.count - последний <= 16,
                      let край = блок.lastIndex(where: { $0 != 0 }), край < 48
                else { throw CocoaError(.fileReadCorruptFile) }
                let конверт = Data(части.prefix(последний + 1))
                let адрес: UInt64
                let поле: UInt64
                if блок[0] == 8 {
                    guard пуста, !ожидается, блок[9] < 7, (try? ModelStepJSON.decodeRequest(Self.раскрытьЗапрос(конверт, после: входХолста))) != nil
                    else { throw CocoaError(.fileReadCorruptFile) }
                    if началоПакета?.конец == 0, граница == nil {
                        // Неполный адрес нужен только для сверки префикса. Позицию задаст гость.
                        адрес = блок.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(fromByteOffset: 1, as: UInt64.self)) }
                        guard адрес < 1 << 48, адрес <= (смещение - 4096) / 512,
                              край < 9 || адрес >= 2 else { throw CocoaError(.fileReadCorruptFile) }
                    } else {
                        guard граница == принятоРанее, принятоРанее > границаЗапроса
                        else { throw CocoaError(.fileReadCorruptFile) }
                        адрес = принятоРанее
                    }
                    поле = UInt64(блок[9]) | UInt64(конверт.count) << 8
                } else {
                    guard let ответ = try? JSONDecoder().decode(ModelStepResponse.self, from: конверт),
                          проверитьОтвет(ответ) else { throw CocoaError(.fileReadCorruptFile) }
                    адрес = границаЗапроса
                    поле = UInt64(конверт.count)
                }
                let ссылка = [адрес.littleEndian, поле.littleEndian].withUnsafeBytes { Data($0) }
                let заголовок = Data([блок[0]]) + ссылка
                let эталон = заголовок + Data(SHA256.hash(data: цепь + заголовок))
                guard эталон.starts(with: блок.prefix(край + 1)) else { throw CocoaError(.fileReadCorruptFile) }
                // Отмена связывает всю оборванную запись с предыдущей цепочкой.
                цепь = Data(SHA256.hash(data: цепь + блок))
                конец += 49
                guard отметка?.конец != конец else { throw CocoaError(.fileReadCorruptFile) }
                оборванЗаголовок = true
                continue
            }
            if сумма != блок.suffix(32) {
                // Только последний неопубликованный фрагмент. Нули в данных остаются
                // как есть, а весь пакет подлежит отмене. Чтение диск не меняет.
                let записано = блок.suffix(32).lastIndex(where: { $0 != 0 }).map { $0 - 16 } ?? 0
                guard единый, блок[0] == 9, дополнитьЗапись == nil,
                      записано < 32, блок.suffix(32).prefix(записано) == сумма.prefix(записано)
                else { throw CocoaError(.fileReadCorruptFile) }
                толькоНулевойХвост = true
                дополнитьЗапись = (смещение + конец + UInt64(17 + записано), Data(сумма.dropFirst(записано)))
            }
            конец += 49
            let допуск = границаВерсииЖурнала[Int(блок[0])]
            if let отметка, конец == отметка.конец {
                guard допуск & (единый ? 2 : 4) != 0,
                      сумма == отметка.сумма else { throw CocoaError(.fileReadCorruptFile) }
            }
            if блок[0] == 9, части.isEmpty { началоПакета = (конец - 49, цепь) }
            цепь = сумма
            let данные = Data(блок[1..<17])
            if блок[0] == 9 {
                guard единый, части.count < ModelStepJSON.maximumEnvelopeBytes
                else { throw CocoaError(.fileReadCorruptFile) }
                части.append(данные)
                continue
            }
            guard части.isEmpty || блок[0] == 8 || блок[0] == 11 else { throw CocoaError(.fileReadCorruptFile) }
            // Старый журнал допускает одиночное намерение. Новая пара должна совпасть.
            if блок[0] == 5 {
                guard намерение == данные else { throw CocoaError(.fileReadCorruptFile) }
                намерение = nil
                if допуск & 1 != 0, версия == цепь { срез = найденныйВызов }
                continue
            }
            намерение = nil
            switch блок[0] {
            case 10:
                guard единый, пуста, !ожидается, границаЗапроса == принятоРанее,
                      разрешёнПереход(ответ: false), let входХолста,
                      данные == Data(SHA256.hash(data: входХолста).prefix(16))
                else { throw CocoaError(.fileReadCorruptFile) }
                принятьЗапуск()
                if поиск != nil { try найденныйВызов.принять(выбран ? .запуск : .другойВызов) }
            case 11:
                let адрес = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(as: UInt64.self)) }
                let длина = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(fromByteOffset: 8, as: UInt64.self)) }
                guard единый, адрес == границаЗапроса, длина > 0, длина <= части.count,
                      части.count - Int(длина) < 16, части.dropFirst(Int(длина)).allSatisfy({ $0 == 0 }),
                      let ответ = try? JSONDecoder().decode(ModelStepResponse.self, from: части.prefix(Int(длина))),
                      проверитьОтвет(ответ) else { throw CocoaError(.fileReadCorruptFile) }
                принятьОтвет(ответ)
                if let поиск {
                    try найденныйВызов.принять(ответ.invocationID == поиск ? .ответ(ответ) : .другойВызов)
                }
                части = Data()
            case 8:
                вызовНачат = false
                ответХолста = nil
                let адрес = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(as: UInt64.self)) }
                // До первой выдачи клавиш запись 6 ещё отсутствует. Запрос уже
                // содержит обе совпадающие границы. С гостем сверяем их при открытии.
                if единый, !естьОпора, граница == nil, границаЗапроса == 0,
                   адрес >= 2, адрес < 1 << 48, адрес <= (смещение - 4096) / 512 {
                    граница = адрес
                    принятоРанее = адрес
                }
                guard единый, !ожидается, пуста, адрес == принятоРанее, адрес == граница,
                      адрес > границаЗапроса, данные[8] < 7, данные.dropFirst(13).allSatisfy({ $0 == 0 })
                else { throw CocoaError(.fileReadCorruptFile) }
                let длина = данные.withUnsafeBytes { Int(UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: 9, as: UInt32.self))) }
                guard длина <= части.count, части.count - длина < 16,
                      части.dropFirst(длина).allSatisfy({ $0 == 0 }) else { throw CocoaError(.fileReadCorruptFile) }
                // В прежнем формате сохранялась только ссылка на лист.
                запросИзЖурнала = true
                безОтмены = true
                листЗапроса = nil
                let основаЗапроса = входХолста
                входХолста = nil
                выбран = false
                if длина > 0 {
                    let байты = try Self.раскрытьЗапрос(Data(части.prefix(длина)), после: основаЗапроса)
                    let запрос = try ModelStepJSON.decodeRequest(байты)
                    if let поиск {
                        выбран = запрос.invocationID == поиск
                        try найденныйВызов.принять(выбран ? .запрос(запрос) : .другойВызов)
                    }
                    if let ввод = запрос.messages.last, ввод.role == .user {
                        листЗапроса = .init(граница: адрес, номер: данные[8], текст: ввод.content)
                    }
                    входХолста = байты
                }
                части = Data()
                границаЗапроса = адрес
            case 7:
                guard единый else { throw CocoaError(.fileReadCorruptFile) }
                резервКлавиши = данные
            case 1: принятьКлавишу(данные)
            case 2, 6:
                guard !ожидается, !пуста, блок[0] == 2 || !естьОпора else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                естьОпора = true
                let поле = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(as: UInt64.self)) }
                let размер = Int(поле >> 48) + 1
                граница = поле & 0x0000_ffff_ffff_ffff
                guard размер == 1 || (единый && размер <= 4 && размер <= записи.count &&
                    Int(поле & 7) + размер * 2 <= 8) else { throw CocoaError(.fileReadCorruptFile) }
                if блок[0] == 2 { выданоВГруппе = размер }
                принятоРанее = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(fromByteOffset: 8, as: UInt64.self)) }
                guard let граница, граница < 1 << 48, принятоРанее >= 2, принятоРанее <= граница
                else { throw CocoaError(.fileReadCorruptFile) }
                if блок[0] == 2 {
                    намерение = данные
                    ожидается = true
                }
            case 3, 4:
                guard ожидается else { throw CocoaError(.fileReadCorruptFile) }
                if блок[0] == 3 {
                    guard let начало = граница, начало < (1 << 48) - 2 else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    // Подтверждение гостя продолжает проверенную отметку намерения.
                    if отметка?.конец == конец - 49 { послеОтметки = конец }
                    let число = Int(данные[0]) + 1
                    guard число <= выданоВГруппе, данные.dropFirst().allSatisfy({ $0 == 0 }),
                          начало + UInt64(2 * число) < 1 << 48 else { throw CocoaError(.fileReadCorruptFile) }
                    записи.removeFirst(число)
                    граница = начало + UInt64(2 * число)
                    принятоРанее = начало + UInt64(2 * число)
                }
                ожидается = false
                выданоВГруппе = 1
            default: throw CocoaError(.fileReadCorruptFile)
            }
            if допуск & 1 != 0, версия == цепь {
                срез = найденныйВызов
            }
        }
        if версия != nil {
            guard let срез else { throw CocoaError(.fileReadNoSuchFile) }
            найденныйВызов = срез
        }
        if !части.isEmpty {
            guard let началоПакета, послеОтметки == началоПакета.конец, !ожидается
            else { throw CocoaError(.fileReadCorruptFile) }
            обрывПакета = (началоПакета.версия, Data(SHA256.hash(data: части).prefix(16)))
        }
        guard резервКлавиши == nil else { throw CocoaError(.fileReadCorruptFile) }
        // После подтверждения или разрешения повтора мог исчезнуть весь
        // следующий пакет намерения. До ответа гостя выдача закрыта.
        // Проверенная отметка последней клавиши исключает последующую выдачу.
        // Метка внутри журнала не отменяет записанное после неё намерение.
        if поиск != nil { return }
        var признаки = ожидается ? 1 : 0
        if !пуста { признаки |= 2 }
        if граница != nil { признаки |= 4 }
        if let отметка, отметка.событие != nil, отметка.конец == конец { признаки |= 8 }
        // Без отметки проверяем место следующей пары до подключения гостя.
        // Позиционное чтение сохраняет курсор дописывания журнала.
        if единый, отметка == nil, !ожидается, !пуста, let граница {
            guard граница <= (смещение - 4096) / 512 else { throw CocoaError(.fileReadCorruptFile) }
            if граница + 2 <= (смещение - 4096) / 512 {
                var пара = Data(count: 1024)
                let прочитано = пара.withUnsafeMutableBytes {
                    pread(fd, $0.baseAddress, $0.count, off_t(граница * 512))
                }
                guard прочитано == пара.count else { throw CocoaError(.fileReadCorruptFile) }
                if пара.allSatisfy({ $0 == 0 }) { признаки |= 16 }
            } else {
                признаки |= 16
            }
        }
        расчётнаяГраница = расчётГраницыВвода[признаки] == 1
        if расчётнаяГраница { ожидается = true }
        // Единый диск сохраняет подтверждённую пару и после опустошения очереди.
        // До сверки с новым гостем выдача вновь поступивших клавиш закрыта.
        if !ожидается && !единый { граница = nil }
        восстановить = граница != nil
        журнал = файл
        if зеркало && ожидается {
            guard сведения.st_dev == образ.st_dev, сведения.st_ino == образ.st_ino,
                  let граница, смещение >= 4096,
                  граница + UInt64(2 * выданоВГруппе) <= (смещение - 4096) / 512
            else { throw CocoaError(.fileReadCorruptFile) }
            try дополнитьЗеркало(файл, сектор: граница)
        }
        if единый { try проверитьПарыВыдачи() }
    }

    fileprivate func проверитьРост(_ источник: FileHandle, _ копия: FileHandle,
                                   начало: UInt64, новое: UInt64, конец: UInt64) throws {
        let а = try Self.прочитатьОтметку(источник.fileDescriptor)
        let б = try Self.прочитатьОтметку(копия.fileDescriptor)
        guard а?.конец == б?.конец, а?.сумма == б?.сумма, а?.событие == б?.событие,
              try копия.seekToEnd() == новое + (конец - начало)
        else { throw CocoaError(.fileReadCorruptFile) }
        try источник.seek(toOffset: 0)
        try копия.seek(toOffset: 0)
        func сверить(_ длина: UInt64, нули: Bool = false) throws {
            var остаток = длина
            while остаток > 0 {
                let n = Int(min(остаток, 1 << 20))
                let эталон = нули ? Data(count: n) : try источник.read(upToCount: n)
                guard let эталон, эталон.count == n, try копия.read(upToCount: n) == эталон
                else { throw CocoaError(.fileReadCorruptFile) }
                остаток -= UInt64(n)
            }
        }
        try сверить(начало)
        try сверить(новое - начало, нули: true)
        if let ремонт = дополнитьЗапись {
            try сверить(ремонт.позиция - начало)
            guard try копия.read(upToCount: ремонт.блок.count) == ремонт.блок
            else { throw CocoaError(.fileReadCorruptFile) }
            try источник.seek(toOffset: ремонт.позиция + UInt64(ремонт.блок.count))
        }
        let позиция = try источник.offset()
        try сверить(конец - позиция)
        // Побайтное совпадение не исключает повреждения исходной выдачи.
        try проверитьПарыВыдачи(копия)
    }

    // До публикации копии все восстановленные события должны быть в самом образе.
    fileprivate func дополнитьКопию(_ файл: FileHandle, сдвиг: UInt64 = 0) throws {
        guard let ремонт = дополнитьЗапись else { return }
        try файл.seek(toOffset: ремонт.позиция + сдвиг)
        try файл.write(contentsOf: ремонт.блок)
    }

    private mutating func сохранить(_ тип: UInt8, _ данные: Data, вход: Data = Data(), перед: ArraySlice<Data> = []) -> Bool {
        if let ожидаемыйТип = началоРешения.first, тип != ожидаемыйТип {
            if тип == 1 { сбой = true }
            return false
        }
        guard !сбой, данные.count == 16 else { return false }
        guard let журнал else { return true }
        let единый = смещение != 0
        let признаки = (единый ? 1 : 0) | (естьОпора ? 2 : 0)
        guard тип < 12 else { return false }
        let типы = пакетыЖурнала[признаки * 12 + Int(тип)]
        guard let последний = типы.last else { return false }
        do {
            // Чтение и перенос не меняют источник. До замены отметки восстанавливаем журнал.
            if дополнитьЗапись != nil {
                let конец = try журнал.offset()
                try дополнитьКопию(журнал)
                try журнал.synchronize()
                try журнал.seek(toOffset: конец)
                дополнитьЗапись = nil
            }
            if смещение == 0 && тип == 3 && записи.count == 1 {
                // Гость уже подтвердил последнюю запись. Старый полный журнал
                // при обрыве между снятием отметки и очисткой допускает сверку.
                if fremovexattr(журнал.fileDescriptor, Self.отметка, 0) != 0 && errno != ENOATTR && errno != ENOTSUP {
                    throw CocoaError(.fileWriteUnknown)
                }
                try журнал.truncate(atOffset: 0)
                try журнал.seek(toOffset: 0)
                цепь = основа
                естьОпора = false
            } else {
                // Опора фиксирует позицию гостя перед первой выдачей этой очереди.
                var пакет = Data()
                func добавитьБлок(_ код: UInt8, _ часть: Data) {
                    let блок = Data([код]) + часть
                    цепь = Data(SHA256.hash(data: цепь + блок))
                    пакет.append(блок)
                    пакет.append(цепь)
                }
                // Отделяем проверенные фрагменты оборванного пакета до новой записи.
                if let обрывПакета {
                    if let сумма = обрывПакета.сумма { добавитьБлок(12, сумма) }
                    self.обрывПакета = nil
                }
                for i in stride(from: 0, to: вход.count, by: 16) {
                    var часть = Data(вход[i..<min(i + 16, вход.count)])
                    часть.count = 16
                    добавитьБлок(9, часть)
                }
                // Каждая клавиша сохраняет свою пару и звено цепи. Отметка относится к последней.
                for клавиша in перед {
                    for код in типы { добавитьБлок(код, клавиша) }
                }
                for код in типы { добавитьБлок(код, данные) }
                if тип == 2 { естьОпора = true }
                if смещение != 0 {
                    let позиция = try журнал.offset()
                    let конец = позиция + UInt64(пакет.count)
                    if (позиция + 4095) / 4096 < (конец + 4095) / 4096 {
                        try журнал.truncate(atOffset: (конец + 4095) / 4096 * 4096)
                        try журнал.seek(toOffset: позиция)
                    }
                }
                try журнал.write(contentsOf: пакет.dropFirst(началоРешения.count))
                if !началоРешения.isEmpty {
                    try журнал.synchronize()
                    началоРешения = Data()
                }
            }
            // Событие должно пережить выход ещё до первого запроса гостя.
            if границаВерсииЖурнала[Int(последний)] & (единый ? 2 : 4) != 0 {
                let конец = try журнал.offset() - смещение
                var блок = withUnsafeBytes(of: конец.littleEndian) { Data($0) } + цепь
                if тип == 1 { блок.append(данные) }
                let код = блок.withUnsafeBytes {
                    fsetxattr(журнал.fileDescriptor, Self.отметка, $0.baseAddress, $0.count, 0, 0)
                }
                // Без атрибутов сохраняется синхронизация, но потеря целого хвоста может быть незаметна.
                guard код == 0 || errno == ENOTSUP else { throw CocoaError(.fileWriteUnknown) }
                try журнал.synchronize()
            }
            return true
        } catch {
            сбой = true
            return false
        }
    }

    // Return и Enter цифрового блока передают гостю одно нажатие с признаком Shift.
    static func возврат(код: UInt16, сдвиг: Bool) -> Data? {
        guard код == 36 || код == 76 else { return nil }
        var запись = Data(count: 16)
        запись[0] = 6
        запись[8] = сдвиг ? 1 : 0
        return запись
    }

    @discardableResult
    mutating func добавить(_ запись: Data) -> Bool {
        добавитьГруппу([запись])
    }

    mutating func добавитьГруппу(_ группа: [Data]) -> Bool {
        guard let последняя = группа.last, группа.count <= 4,
              группа.count == 1 || смещение != 0,
              группа.allSatisfy({ $0.count == 16 }),
              сохранить(1, последняя, перед: группа.dropLast()) else { return false }
        for запись in группа { принятьКлавишу(запись) }
        return true
    }

    // Счётчик относится к текущему подключению, дисковую границу проверяем отдельно.
    private var позицияГостя: UInt8 = 0
    private var остатокИзЖурнала = 0
    private(set) var кадрИзЖурнала = false

    fileprivate mutating func начатьСеансОкна() {
        остатокИзЖурнала = записи.count
    }

    mutating func подтвердитьГостя(_ сектор: UInt64, заголовок: UInt64) -> Bool {
        guard заголовок >> 56 == 0x52 else { return false }
        var следующая = позицияГостя
        if ожидается && !восстановить {
            for _ in 0..<выданоВГруппе { следующая = следующаяПозицияВвода[Int(следующая)] }
        }
        let принято = заголовок & 0x0000_ffff_ffff_ffff
        let до = записи.count
        guard UInt8(truncatingIfNeeded: заголовок >> 48) == следующая,
              выданоВГруппе > 1 ? сверитьГруппу(сектор: сектор, принято: принято)
                                : подтвердить(сектор, принято: принято) else { return false }
        // Подтверждение может снять только префикс группы. Новые клавиши идут следом.
        let снято = до - записи.count
        кадрИзЖурнала = снято > 0 && снято <= остатокИзЖурнала
        остатокИзЖурнала = max(0, остатокИзЖурнала - снято)
        позицияГостя = следующая
        return true
    }

    mutating func подтвердить(_ сектор: UInt64, принято: UInt64) -> Bool {
        guard выданоВГруппе == 1, !сбой, принято >= 2, принято <= сектор, сектор < 1 << 48 else { return false }
        if ожидается, let граница {
            var индекс = восстановить ? 1 : 0
            if граница == сектор && принятоРанее == принято { индекс |= 2 }
            if сектор == граница + 2 && принято == сектор { индекс |= 4 }
            switch решениеВвода[индекс] {
            case 1:
                if расчётнаяГраница && !записатьНамерение(граница) { return false }
            case 2:
                guard расчётнаяГраница || сохранить(4, Data(repeating: 0, count: 16)) else { return false }
                ожидается = false
            default: return false
            }
        } else if let граница, сектор != граница || принято != принятоРанее {
            return false
        }
        if ожидается {
            guard сохранить(3, Data(repeating: 0, count: 16)) else { return false }
            записи.removeFirst()
            if записи.isEmpty {
                записи = []
            } else if записи.startIndex >= 256 && записи.startIndex >= записи.count {
                записи = ArraySlice(Array(записи))
            }
            ожидается = false
        }
        расчётнаяГраница = false
        восстановить = false
        принятоРанее = принято
        граница = сектор
        return true
    }

    // Страница живёт в госте до исчерпания. Намерение синхронизируется до выдачи.
    private var остатокСтраницы = 0
    mutating func передатьСтраницу(группировать: Bool = false) -> Data? {
        let готово = остатокСтраницы == 0 ? 256 - Int(позицияГостя) : остатокСтраницы
        if !группировать || выдатьГруппу(готово: готово) == nil {
            guard передать() != nil else { return nil }
        }
        var ответ = Data(repeating: 0, count: 512)
        ответ[0] = 1
        if остатокСтраницы == 0 {
            let начало = Int(позицияГостя)
            остатокСтраницы = min(256 - начало, записи.count)
            ответ[1] = позицияГостя
            ответ[2] = UInt8(остатокСтраницы - 1)
            ответ.count = 512 + 16 * начало
            for запись in записи.prefix(остатокСтраницы) { ответ.append(запись) }
            ответ.count = 4608
        }
        ответ[4] = UInt8(выданоВГруппе - 1)
        остатокСтраницы -= выданоВГруппе
        return ответ
    }

    // Ссылка на принятую пару листов. Подготовка не подтверждает внешний вызов.
    // Считаем только зафиксированные переходы FUMA. Начало не доказывает доставку.
    struct УчётХолста: Equatable {
        fileprivate(set) var запусков: UInt64 = 0
        fileprivate(set) var ответов: UInt64 = 0
        fileprivate(set) var байтовОтветов: UInt64 = 0
        var безОтвета: UInt64 { запусков - ответов }
    }
    private(set) var учётХолста = УчётХолста()

    private mutating func принятьЗапуск() {
        запрошенДопуск = false
        вызовНачат = true
        учётХолста.запусков += 1
    }

    private mutating func принятьОтвет(_ ответ: ModelStepResponse) {
        ответХолста = ответ
        учётХолста.ответов += 1
        учётХолста.байтовОтветов += UInt64(ответ.metrics.outputBytes)
    }

    private(set) var вызовНачат = false
    private(set) var ответХолста: ModelStepResponse?
    private(set) var входХолста: Data?

    private func разрешёнПереход(ответ: Bool) -> Bool {
        let индекс = (вызовНачат ? 1 : 0) | (ответХолста == nil ? 0 : 2) | (ответ ? 4 : 0)
        return переходВызоваХолста[индекс] == (ответ ? 2 : 1)
    }

    private var запросИзЖурнала = false
    // Один и тот же переход для живого ввода и воспроизведения журнала.
    private var безОтмены = false
    private mutating func принятьКлавишу(_ данные: Data) {
        запрошенДопуск = false
        записи.append(данные)
        if данные.first != 2 && !(данные.first == 6 && данные[данные.startIndex + 8] == 0) {
            безОтмены = false
        }
    }

    private var листЗапроса: ПробаVirtIO.ЛистГостя?

    func пакетХолста(для лист: ПробаVirtIO.ЛистГостя) -> Data? {
        guard let текст = актуальныйОтвет(для: лист)?.output.content,
              !текст.isEmpty, текст.utf8.count <= 4096 else { return nil }
        if текст.hasPrefix("FUMA1 ") { return Self.командыРисунка(текст) }
        var пакет = Data(count: 512)
        пакет[0] = 2
        пакет[2] = UInt8(truncatingIfNeeded: текст.utf8.count)
        пакет[3] = UInt8(текст.utf8.count >> 8)
        пакет.append(contentsOf: текст.utf8)
        пакет.count = 4608
        return пакет
    }

    // Страница VirtIO. По пять UInt16 на команду, координаты от верхнего левого угла.
    static func командыРисунка(_ текст: String) -> Data? {
        guard текст.hasPrefix("FUMA1 "), текст.utf8.count <= 4096,
              let пути = try? JSONDecoder().decode([[[Int]]].self, from: Data(текст.utf8.dropFirst(6))),
              (1...64).contains(пути.count), пути.reduce(0, { $0 + $1.count }) <= 256 else { return nil }
        var пакет = Data(count: 512)
        пакет[0] = 2
        пакет[1] = 1
        for путь in пути {
            guard !путь.isEmpty else { return nil }
            var состояние = 0
            for (i, команда) in путь.enumerated() {
                guard let код = команда.first, (0...3).contains(код),
                      команда.count == [3, 3, 5, 1][код] else { return nil }
                состояние = Int(переходКонтура[состояние * 4 + код])
                guard состояние != 0, (состояние == 3) == (i == путь.count - 1) else { return nil }
                for j in 0..<5 {
                    let число = j < команда.count ? команда[j] : 0
                    guard (0...(j.isMultiple(of: 2) ? 480 : 720)).contains(число) else { return nil }
                    пакет.append(UInt8(truncatingIfNeeded: число))
                    пакет.append(UInt8(число >> 8))
                }
            }
        }
        let длина = пакет.count - 512
        пакет[2] = UInt8(truncatingIfNeeded: длина)
        пакет[3] = UInt8(длина >> 8)
        пакет.count = 4608
        return пакет
    }

    func актуальныйОтвет(для лист: ПробаVirtIO.ЛистГостя) -> ModelStepResponse? {
        guard пуста, !сбой, !ожидается, !восстановить, принятоРанее == границаЗапроса,
              let листЗапроса, лист.граница == листЗапроса.граница,
              листЗапроса.совпадаетСодержимое(лист) else { return nil }
        return ответХолста
    }

    // Состояние обмена с гостем не переносится через открытие диска.
    private var запрошенДопуск = false

    mutating func запросДопуска() -> Data {
        запрошенДопуск = true
        return Data([6, UInt8(индексПодготовки())]) + Data(count: 510)
    }

    func разрешилГость(_ лист: ПробаVirtIO.ЛистГостя) -> Bool {
        guard let код = лист.допускПодготовки, let листЗапроса,
              лист.граница == листЗапроса.граница, листЗапроса.совпадаетСодержимое(лист),
              код == UInt8(индексПодготовки() * 2 + 1) else { return false }
        return true
    }

    mutating func запустить(_ модель: CodexCLIContinuation, после лист: ПробаVirtIO.ЛистГостя) -> Task<ModelStepResponse, Error>? {
        // Один ответ завершает обмен, в том числе при отказе или несовпадении листа.
        defer { запрошенДопуск = false }
        guard let входХолста, let вход = try? ModelStepJSON.decodeRequest(входХолста) else { return nil }
        var индекс = запросИзЖурнала ? 1 : 0
        if запрошенДопуск { индекс |= 2 }
        if разрешилГость(лист) { индекс |= 4 }
        if модель.isCatalogVerified && вход.provider == модель.provider { индекс |= 8 }
        guard полномочиеВызоваХолста[индекс] == 1, let запрос = начатьВызов() else { return nil }
        return Task { try await модель.complete(запрос) }
    }

    // Утрата всего хвоста запуска неотличима от подготовки без внешней отметки.
    private func индексПодготовки() -> Int {
        var индекс = запросИзЖурнала ? 1 : 0
        if запросИзЖурнала, let журнал,
           let метка = try? Self.прочитатьОтметку(журнал.fileDescriptor) {
            if метка.событие == nil { индекс |= 2 }
            if метка.сумма == цепь { индекс |= 4 }
            if let позиция = try? журнал.offset(), позиция >= смещение,
               метка.конец == позиция - смещение { индекс |= 8 }
        }
        return индекс
    }

    mutating func начатьВызов() -> ModelStepRequest? {
        guard !восстановить, !ожидается, пуста, границаЗапроса == принятоРанее,
              разрешёнПереход(ответ: false), let входХолста,
              let запрос = try? ModelStepJSON.decodeRequest(входХолста),
              допускПодготовкиХолста[индексПодготовки()] == 1, сохранить(10, Data(SHA256.hash(data: входХолста).prefix(16))) else { return nil }
        принятьЗапуск()
        return запрос
    }

    private func проверитьОтвет(_ ответ: ModelStepResponse) -> Bool {
        guard разрешёнПереход(ответ: true), let входХолста,
              let запрос = try? ModelStepJSON.decodeRequest(входХолста),
              ответ.schemaVersion == 1, ответ.invocationID == запрос.invocationID,
              ответ.inputSHA256 == (try? ModelStepJSON.inputSHA256(for: запрос)),
              ответ.provider == запрос.provider, ответ.status == "completed",
              ответ.output.finishReason == "stop", ответ.metrics.outputBytes == ответ.output.content.utf8.count,
              ответ.metrics.inputBytes == запрос.messages.reduce(0, { $0 + $1.content.utf8.count }),
              ответ.metrics.outputBytes <= запрос.limits.maxOutputBytes else { return false }
        return true
    }

    mutating func завершитьВызов(_ ответ: ModelStepResponse) -> Bool {
        guard проверитьОтвет(ответ), let байты = try? ModelStepJSON.encodeResponse(ответ),
              байты.count <= ModelStepJSON.maximumEnvelopeBytes else { return false }
        let ссылка = [границаЗапроса.littleEndian, UInt64(байты.count).littleEndian].withUnsafeBytes { Data($0) }
        guard сохранить(11, ссылка, вход: байты) else { return false }
        принятьОтвет(ответ)
        return true
    }
    // Тип 8. Полный JSON либо FF 01, начало и длина совпадения (UInt32 LE),
    // SHA-256 результата, оставшиеся байты и ненулевой конец для разбора обрыва.
    static func сжатьЗапрос(_ вход: Data, после основы: Data?) -> Data {
        guard let основы, вход.count <= ModelStepJSON.maximumEnvelopeBytes else { return вход }
        var участок = 0..<0
        var начало = 0
        основы.withUnsafeBytes { (a: UnsafeRawBufferPointer) in
            вход.withUnsafeBytes { (b: UnsafeRawBufferPointer) in
                for i in 0..<min(a.count, b.count) {
                    if a[i] != b[i] { начало = i + 1 }
                    else if i + 1 - начало > участок.count { участок = начало..<(i + 1) }
                }
            }
        }
        // Даже при округлении гарантированно экономим хотя бы один блок.
        guard участок.count >= 43 + 16 else { return вход }
        var запись = Data([0xff, 1])
        for значение in [участок.lowerBound, участок.count] {
            withUnsafeBytes(of: UInt32(значение).littleEndian) { запись.append(contentsOf: $0) }
        }
        запись.append(contentsOf: SHA256.hash(data: вход))
        запись.append(вход.prefix(участок.lowerBound))
        запись.append(вход.dropFirst(участок.upperBound))
        запись.append(1)
        return запись
    }

    static func раскрытьЗапрос(_ запись: Data, после основы: Data?) throws -> Data {
        guard запись.first == 0xff else { return запись }
        guard let основы, запись.count >= 43, запись.dropFirst().first == 1, запись.last == 1
        else { throw CocoaError(.fileReadCorruptFile) }
        func число(_ i: Int) -> Int {
            запись.withUnsafeBytes { Int(UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: i, as: UInt32.self))) }
        }
        let начало = число(2), длина = число(6)
        guard начало <= запись.count - 43, длина > 0, начало + длина <= основы.count,
              запись.count - 43 + длина <= ModelStepJSON.maximumEnvelopeBytes
        else { throw CocoaError(.fileReadCorruptFile) }
        let части = запись.dropFirst(42).dropLast()
        var вход = Data(части.prefix(начало))
        вход.append(основы.dropFirst(начало).prefix(длина))
        вход.append(части.dropFirst(начало))
        guard SHA256.hash(data: вход).elementsEqual(запись.dropFirst(10).prefix(32))
        else { throw CocoaError(.fileReadCorruptFile) }
        return вход
    }

    // Сохраняем максимальный хвост полных пар, который принимает контракт адаптера.
    // Единственный идентификатор создаётся до подбора. На диск уходит только итог.
    static func упаковатьУточнение(_ сообщения: [ModelMessage], провайдер: ModelProviderIdentity,
                                   вызов: String = UUID().uuidString.lowercased()) -> Data? {
        guard let инструкция = сообщения.first, инструкция.role == .system,
              let ввод = сообщения.last, ввод.role == .user, сообщения.count.isMultiple(of: 2) else { return nil }
        func пакет(_ пар: Int) -> Data? {
            let состав = [инструкция] + сообщения.suffix(2 * пар + 1)
            let запрос = ModelStepRequest(schemaVersion: 1, invocationID: вызов,
                provider: провайдер, messages: Array(состав),
                responseFormat: "text", limits: .init(maxOutputBytes: 4096, timeoutMilliseconds: 60_000),
                capabilities: .init(tools: false, files: false, network: false))
            guard let байты = try? ModelStepJSON.encodeRequest(запрос),
                  (try? ModelStepJSON.decodeRequest(байты)) == запрос else { return nil }
            return байты
        }
        var верх = (сообщения.count - 2) / 2
        if let все = пакет(верх) { return все }
        var низ = 0
        var итог: Data?
        while низ < верх {
            let середина = (низ + верх) / 2
            if let данные = пакет(середина) {
                итог = данные
                низ = середина + 1
            } else {
                верх = середина
            }
        }
        return итог
    }

    private(set) var границаЗапроса: UInt64 = 0

    @available(macOS 27.0, *)
    mutating func отметитьЗапрос(_ лист: ПробаVirtIO.ЛистГостя, провайдер: ModelProviderIdentity = CodexCLIContinuation.descriptor) -> Bool {
        guard смещение != 0, !восстановить, !ожидается, пуста,
              лист.граница == принятоРанее, лист.граница == граница,
              лист.граница > границаЗапроса, лист.номер < 7, !лист.текст.isEmpty else { return false }
        var сообщения = [ModelMessage(role: .system, content: ИнструкцияХолста.рисунок)]
        if let ранее = листЗапроса, let входХолста, let прошлый = try? ModelStepJSON.decodeRequest(входХолста) {
            var индекс = ранее.номер == лист.номер ? 1 : 0
            if лист.текст.utf8.count > ранее.текст.utf8.count && лист.текст.utf8.starts(with: ранее.текст.utf8) { индекс |= 2 }
            if безОтмены { индекс |= 4 }
            if прошлый.provider == провайдер { индекс |= 8 }
            if контекстУточнения[индекс] == 1,
               прошлый.messages.first?.role == .system, прошлый.messages.count.isMultiple(of: 2),
               прошлый.messages.dropFirst().enumerated().allSatisfy({
                   $0.element.role == ($0.offset.isMultiple(of: 2) ? .user : .assistant)
               }) {
                // Последний вопрос переносим только вместе с проверенным ответом.
                сообщения.append(contentsOf: прошлый.messages.dropFirst().dropLast())
                if let ответ = ответХолста, !ответ.output.content.isEmpty, let вопрос = прошлый.messages.last {
                    сообщения.append(вопрос)
                    сообщения.append(.init(role: .assistant, content: ответ.output.content))
                }
            }
        }
        сообщения.append(.init(role: .user, content: лист.текст))
#if FUMA_DISK_PROFILE
        let вызов = пробаЗапроса?.вызов ?? UUID().uuidString.lowercased()
        let основа = пробаЗапроса?.полный == true ? nil : входХолста
#else
        let вызов = UUID().uuidString.lowercased()
        let основа = входХолста
#endif
        guard let байты = Self.упаковатьУточнение(сообщения, провайдер: провайдер, вызов: вызов) else {
            сбой = true
            return false
        }
        let запись = Self.сжатьЗапрос(байты, после: основа)
        let поле = UInt64(лист.номер) | UInt64(запись.count) << 8
        let ссылка = [лист.граница.littleEndian, поле.littleEndian].withUnsafeBytes { Data($0) }
        guard сохранить(8, ссылка, вход: запись) else { return false }
        входХолста = байты
        вызовНачат = false
        ответХолста = nil
        запрошенДопуск = false
        запросИзЖурнала = false
        безОтмены = true
        листЗапроса = лист
        границаЗапроса = лист.граница
        return true
    }

    // Старшие 16 бит номера сектора в намерении хранят размер минус один.
    // Ноль сохраняет формат одиночной выдачи. Группа не пересекает страницу.
    mutating func выдатьГруппу(готово: Int) -> [Data]? {
        guard !сбой, смещение >= 4096, let граница, !восстановить, !ожидается,
              готово >= 2, !расчётнаяГраница else { return nil }
        let предел = sizePolicy[min(4, готово, записи.count) * 8 + Int(граница & 7)]
        guard предел >= 2 else { return nil }
        // Последнее событие уже завершает такт. Хвост остаётся на гостевой странице.
        var маска = 0
        for (i, запись) in записи.prefix(предел - 1).enumerated() {
            if запись[запись.startIndex] == 6 && запись[запись.startIndex + 8] == 1 { маска |= 1 << i }
        }
        let число = min(предел, границаЛиста[маска])
        guard число >= 2, граница + UInt64(2 * число) <= (смещение - 4096) / 512,
              записатьНамерение(граница | (UInt64(число - 1) << 48)) else { return nil }
        выданоВГруппе = число
        ожидается = true
        return Array(записи.prefix(число))
    }

    // Позиционное чтение сохраняет курсор дописывания журнала.
    static func маскаПар(_ файл: FileHandle, сектор: UInt64, число: Int) -> Int? {
        guard let буфер = прочитатьПары(файл, сектор: сектор, число: число) else { return nil }
        return маскаПар(буфер, сектор: сектор)
    }

    private func проверитьПереносГруппы(_ копия: Self) throws {
        guard выданоВГруппе == копия.выданоВГруппе, ожидается == копия.ожидается,
              граница == копия.граница, принятоРанее == копия.принятоРанее
        else { throw CocoaError(.fileReadCorruptFile) }
        guard let другой = копия.журнал else { throw CocoaError(.fileReadCorruptFile) }
        try проверитьПарыВыдачи(другой)
    }

    // Только до подключения VZ, под блокировками каталога и самого диска.
    fileprivate static func подготовитьОкно(_ диск: URL, блокировка: FileHandle) throws -> Self {
        try Self(диск: диск, создать: false, единый: true, поиск: nil, зеркало: true, блокировка: блокировка)
    }

    static func восстановитьЗеркало(_ диск: URL) throws {
        _ = try Self(диск: диск, создать: false, единый: true, поиск: nil, зеркало: true)
    }

    private func дополнитьЗеркало(_ файл: FileHandle, сектор: UInt64) throws {
        guard let исходный = Self.прочитатьПары(файл, сектор: сектор, число: выданоВГруппе)
        else { throw CocoaError(.fileReadCorruptFile) }
        var маскаСекторов = 0
        for номер in 0..<(2 * выданоВГруппе) {
            let начало = номер * 512
            if исходный[начало..<(начало + 512)].contains(where: { $0 != 0 }) {
                маскаСекторов |= 1 << номер
            }
        }
        let решение = repairPolicy[маскаСекторов]
        if решение == 0 { return }
        guard (1...(2 * выданоВГруппе)).contains(решение) else { throw CocoaError(.fileReadCorruptFile) }
        let i = (решение - 1) / 2
        let j = (решение - 1) % 2
        let база = i * 1024
        let p = база + j * 512
        let q = база + (1 - j) * 512
        let номер = сектор + UInt64(p / 512)
        var копия = Data(исходный[q..<(q + 512)])
        func слово(_ k: Int, _ значение: UInt32) {
            withUnsafeBytes(of: значение.littleEndian) { копия.replaceSubrange(k..<(k + 4), with: $0) }
        }
        слово(4, UInt32(номер >> 32) << 8 | UInt32(2 - j))
        слово(12, UInt32(truncatingIfNeeded: номер))
        слово(20, 0)
        let crc = копия.withUnsafeBytes { UInt32(crc32(0, $0.bindMemory(to: UInt8.self).baseAddress, 512)) }
        слово(20, crc)
        var кандидат = исходный
        кандидат.replaceSubrange(p..<(p + 512), with: копия)
        // Проверяем также исходную копию и все остальные пары до первой записи.
        guard исходный[p..<(p + 512)].allSatisfy({ $0 == 0 }),
              let маска = Self.маскаПар(кандидат, сектор: сектор),
              длинаПрефикса(маска: маска) == i + 1,
              Self.прочитатьПары(файл, сектор: сектор, число: выданоВГруппе) == исходный
        else { throw CocoaError(.fileReadCorruptFile) }
        let n = копия.withUnsafeBytes { pwrite(файл.fileDescriptor, $0.baseAddress, $0.count, off_t(номер * 512)) }
        guard n == 512 else { throw POSIXError(.EIO) }
        try файл.synchronize()
    }

    private func проверитьПарыВыдачи(_ другой: FileHandle? = nil) throws {
        guard ожидается else { return }
        guard let граница, смещение >= 4096,
              граница + UInt64(2 * выданоВГруппе) <= (смещение - 4096) / 512,
              let журнал,
              let данные = Self.прочитатьПары(журнал, сектор: граница, число: выданоВГруппе),
              let маска = Self.маскаПар(данные, сектор: граница),
              длинаПрефикса(маска: маска) != nil
        else { throw CocoaError(.fileReadCorruptFile) }
        if let другой, Self.прочитатьПары(другой, сектор: граница, число: выданоВГруппе) != данные {
            throw CocoaError(.fileReadCorruptFile)
        }
    }

    private static func прочитатьПары(_ файл: FileHandle, сектор: UInt64, число: Int) -> Data? {
        guard (1...4).contains(число), сектор >= 2, сектор < 1 << 48 else { return nil }
        var буфер = Data(count: число * 1024)
        let n = буфер.withUnsafeMutableBytes {
            pread(файл.fileDescriptor, $0.baseAddress, $0.count, off_t(сектор * 512))
        }
        return n == буфер.count ? буфер : nil
    }

    static func маскаПар(_ блок: Data, сектор: UInt64) -> Int? {
        guard блок.startIndex == 0, (1024...4096).contains(блок.count), блок.count % 1024 == 0,
              сектор >= 2, сектор < 1 << 48, сектор + UInt64(блок.count / 512) < 1 << 48 else { return nil }
        var маска = 0
        for i in 0..<(блок.count / 1024) {
            let база = i * 1024
            if блок[база..<(база + 1024)].allSatisfy({ $0 == 0 }) { continue }
            var первая = Data()
            for j in 0...1 {
                let p = база + j * 512
                var копия = Data(блок[p..<(p + 512)])
                func слово(_ k: Int) -> UInt32 {
                    копия.withUnsafeBytes { UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: k, as: UInt32.self)) }
                }
                let номер = сектор + UInt64(i * 2 + j)
                let сумма = слово(20)
                guard слово(4) == UInt32(номер >> 32) << 8 | UInt32(2 - j),
                      слово(12) == UInt32(truncatingIfNeeded: номер) else { return nil }
                копия.resetBytes(in: 20..<24)
                let crc = копия.withUnsafeBytes { UInt32(crc32(0, $0.bindMemory(to: UInt8.self).baseAddress, 512)) }
                guard crc == сумма else { return nil }
                копия.resetBytes(in: 4..<8)
                копия.resetBytes(in: 12..<16)
                if j == 0 { первая = копия }
                else if копия != первая { return nil }
            }
            маска |= 1 << i
        }
        return маска
    }

    // Гость независимо проверяет структуру листа и сообщает обе границы.
    mutating func сверитьГруппу(сектор: UInt64, принято: UInt64) -> Bool {
        guard ожидается, выданоВГруппе > 1, let начало = граница, let журнал,
              let маска = Self.маскаПар(журнал, сектор: начало, число: выданоВГруппе),
              сектор == начало + UInt64(2 * маска.nonzeroBitCount),
              принято == (маска == 0 ? принятоРанее : сектор) else { return false }
        return принятьГруппу(маска: маска)
    }

    // Вызывать только после успешного FLUSH либо проверки всех пар при подключении.
    // Повреждение не является пустой парой и не представимо этой маской.
    private func длинаПрефикса(маска: Int) -> Int? {
        guard !сбой, ожидается, (1...4).contains(выданоВГруппе),
              (0...15).contains(маска) else { return nil }
        let индекс = ((выданоВГруппе - 1) * 16 + маска) * 3
        let число = groupPolicy[индекс + (восстановить ? 2 : 1)] - 1
        return (0...выданоВГруппе).contains(число) ? число : nil
    }

    mutating func принятьГруппу(маска: Int) -> Bool {
        guard выданоВГруппе > 1, let начало = граница, let число = длинаПрефикса(маска: маска) else { return false }
        var решение = Data(count: 16)
        if число > 0 { решение[0] = UInt8(число - 1) }
        guard сохранить(число == 0 ? 4 : 3, решение) else { return false }
        if число > 0 {
            записи.removeFirst(число)
            принятоРанее = начало + UInt64(2 * число)
            граница = принятоРанее
        }
        ожидается = false
        восстановить = false
        выданоВГруппе = 1
        return true
    }

    private mutating func записатьНамерение(_ сектор: UInt64) -> Bool {
        let пара = [сектор.littleEndian, принятоРанее.littleEndian].withUnsafeBytes { Data($0) }
        return сохранить(2, пара)
    }

    mutating func передать() -> Data? {
        if смещение != 0, let граница, граница + 2 > (смещение - 4096) / 512 {
            сбой = true
            return nil
        }
        guard let граница, !восстановить, !ожидается, let запись = записи.first else { return nil }
        guard записатьНамерение(граница) else { return nil }
        ожидается = true
        return запись
    }
}

@MainActor
enum ЗавершениеГостя {
    static func разрешить(_ машина: VZVirtualMachine, срок: Duration = .seconds(5),
                           сохранено: () -> Bool, спросить: () -> Bool) async -> Bool {
        let предел = ContinuousClock.now.advanced(by: срок)
        while машина.state != .stopped && машина.state != .error && ContinuousClock.now < предел {
            do { try await Task.sleep(for: .milliseconds(25)) } catch { return false }
        }
        if машина.state == .stopped && сохранено() { return true }
        guard спросить() else { return false }
        if машина.state == .stopped || машина.state == .error { return true }
        guard машина.canStop else { return false }
        do { try await машина.stop() } catch { return false }
        return машина.state == .stopped
    }
}
