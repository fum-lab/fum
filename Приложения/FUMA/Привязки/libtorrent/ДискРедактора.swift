import CryptoKit
import Foundation
import Virtualization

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

    init(_ путь: URL) throws {
        let номер = open(путь.path, O_RDWR | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
        guard номер >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let файл = FileHandle(fileDescriptor: номер, closeOnDealloc: true)
        var сведения = stat()
        guard fstat(номер, &сведения) == 0, сведения.st_mode & S_IFMT == S_IFREG,
              сведения.st_nlink == 1, сведения.st_size >= 4096, сведения.st_size % 4096 == 0
        else { throw CocoaError(.fileReadCorruptFile) }
        let размер = UInt64(сведения.st_size)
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
        if итог > размер {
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
    var пуста: Bool { записи.isEmpty }

    private var журнал: FileHandle?
    private var цепь = Data()
    private var основа = Data()
    private var началоПодтверждения = 0
    private var восстановить = false
    private var принятоРанее: UInt64 = 0
    private(set) var сбой = false

    init() {}

    // Журнал транспорта принадлежит одному образу и одному процессу.
    // Вызывать после остановки VM. Публикуем оба файла одной операцией.
    static func снимок(остановленныйДиск диск: URL, каталог: URL) throws -> URL {
        let номер = open(диск.path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
        guard номер >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        defer { close(номер) }
        let источник = try ОчередьВвода(диск: диск, создать: false)
        defer { withExtendedLifetime(источник) {} }
        guard источник.началоПодтверждения == 0 else { throw CocoaError(.fileReadCorruptFile) }
        let временный = каталог.deletingLastPathComponent().appendingPathComponent(".fum-" + UUID().uuidString)
        let менеджер = FileManager.default
        try менеджер.createDirectory(at: временный, withIntermediateDirectories: false,
                                    attributes: [.posixPermissions: 0o700])
        var опубликовано = false
        defer { if !опубликовано { try? менеджер.removeItem(at: временный) } }
        let копия = временный.appendingPathComponent("live.raw")
        try менеджер.copyItem(at: диск, to: копия)
        let файл = try FileHandle(forUpdating: копия)
        try файл.synchronize()
        try файл.close()
        var новая = try ОчередьВвода(диск: копия)
        for запись in источник.записи {
            guard новая.добавить(запись) else { throw CocoaError(.fileWriteUnknown) }
        }
        if источник.ожидается {
            guard let сектор = источник.граница,
                  новая.подтвердить(сектор, принято: источник.принятоРанее),
                  новая.передать() == источник.записи.first else { throw CocoaError(.fileWriteUnknown) }
        }
        try новая.журнал?.synchronize()
        try новая.журнал?.close()
        let проверка = try ОчередьВвода(диск: копия, создать: false)
        guard проверка.записи == источник.записи, проверка.ожидается == источник.ожидается,
              проверка.граница == источник.граница,
              !источник.ожидается || проверка.принятоРанее == источник.принятоРанее
        else { throw CocoaError(.fileReadCorruptFile) }
        guard renamex_np(временный.path, каталог.path, UInt32(RENAME_EXCL)) == 0 else {
            throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
        }
        опубликовано = true
        return каталог.appendingPathComponent("live.raw")
    }

    init(диск: URL, создать: Bool = true) throws {
        var образ = stat()
        guard lstat(диск.path, &образ) == 0, образ.st_mode & S_IFMT == S_IFREG else {
            throw CocoaError(.fileReadCorruptFile)
        }
        основа = Data("FUMQ1/\(образ.st_dev)/\(образ.st_ino)/\(образ.st_birthtimespec.tv_sec)/\(образ.st_birthtimespec.tv_nsec)".utf8)
        цепь = основа
        let путь = диск.appendingPathExtension("input")
        let fd = open(путь.path, O_RDWR | (создать ? O_CREAT : 0) | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK | O_CLOEXEC, 0o600)
        guard fd >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let файл = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        var сведения = stat()
        guard fstat(fd, &сведения) == 0, сведения.st_mode & S_IFMT == S_IFREG,
              сведения.st_nlink == 1, сведения.st_uid == geteuid(), сведения.st_mode & 0o077 == 0
        else { throw CocoaError(.fileReadCorruptFile) }
        while let блок = try файл.read(upToCount: 49), !блок.isEmpty {
            if блок.count < 49 {
                // Частичное подтверждение дописываем только после сверки с гостем.
                let часть = Data([3] + Array(repeating: UInt8(0), count: 16))
                let полная = часть + Data(SHA256.hash(data: цепь + часть))
                guard ожидается, записи.count > 1, полная.starts(with: блок),
                      try файл.offset() == UInt64(сведения.st_size) else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                началоПодтверждения = блок.count
                break
            }
            let сумма = Data(SHA256.hash(data: цепь + блок.prefix(17)))
            guard сумма == блок.suffix(32) else { throw CocoaError(.fileReadCorruptFile) }
            цепь = сумма
            let данные = Data(блок[1..<17])
            switch блок[0] {
            case 1: записи.append(данные)
            case 2:
                guard !ожидается, !пуста else { throw CocoaError(.fileReadCorruptFile) }
                граница = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(as: UInt64.self)) }
                принятоРанее = данные.withUnsafeBytes { UInt64(littleEndian: $0.loadUnaligned(fromByteOffset: 8, as: UInt64.self)) }
                ожидается = true
            case 3, 4:
                guard ожидается else { throw CocoaError(.fileReadCorruptFile) }
                if блок[0] == 3 { записи.removeFirst() }
                ожидается = false
            default: throw CocoaError(.fileReadCorruptFile)
            }
        }
        восстановить = ожидается
        if !ожидается { граница = nil }
        журнал = файл
    }

    private mutating func сохранить(_ тип: UInt8, _ данные: Data) -> Bool {
        if началоПодтверждения > 0 && тип != 3 {
            if тип == 1 { сбой = true }
            return false
        }
        guard !сбой, данные.count == 16 else { return false }
        guard let журнал else { return true }
        do {
            if тип == 3 && записи.count == 1 {
                try журнал.truncate(atOffset: 0)
                try журнал.seek(toOffset: 0)
                цепь = основа
            } else {
                let блок = Data([тип]) + данные
                цепь = Data(SHA256.hash(data: цепь + блок))
                try журнал.write(contentsOf: (блок + цепь).dropFirst(началоПодтверждения))
                if началоПодтверждения > 0 {
                    try журнал.synchronize()
                    началоПодтверждения = 0
                }
            }
            if тип == 2 { try журнал.synchronize() }
            return true
        } catch {
            сбой = true
            return false
        }
    }

    @discardableResult
    mutating func добавить(_ запись: Data) -> Bool {
        guard сохранить(1, запись) else { return false }
        записи.append(запись)
        return true
    }

    mutating func подтвердить(_ сектор: UInt64, принято: UInt64) -> Bool {
        guard !сбой, принято >= 2, принято <= сектор, сектор < 1 << 48 else { return false }
        if ожидается, let граница {
            var индекс = восстановить ? 1 : 0
            if граница == сектор && принятоРанее == принято { индекс |= 2 }
            if сектор == граница + 2 && принято == сектор { индекс |= 4 }
            switch решениеВвода[индекс] {
            case 1: break
            case 2:
                guard сохранить(4, Data(repeating: 0, count: 16)) else { return false }
                ожидается = false
            default: return false
            }
        } else if let граница, сектор != граница {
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
        восстановить = false
        принятоРанее = принято
        граница = сектор
        return true
    }

    mutating func передать() -> Data? {
        guard let граница, !ожидается, let запись = записи.first else { return nil }
        let пара = [граница.littleEndian, принятоРанее.littleEndian].withUnsafeBytes { Data($0) }
        guard сохранить(2, пара) else { return nil }
        ожидается = true
        return запись
    }
}
