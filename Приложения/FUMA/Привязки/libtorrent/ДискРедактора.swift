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

    mutating func добавить(_ запись: Data) {
        записи.append(запись)
    }

    mutating func подтвердить(_ сектор: UInt64, принято: UInt64) -> Bool {
        guard принято >= 2, принято <= сектор, сектор < 1 << 48,
              !ожидается || принято == сектор else { return false }
        if let граница {
            guard сектор == граница + (ожидается ? 2 : 0) else { return false }
        }
        if ожидается {
            записи.removeFirst()
            if записи.isEmpty {
                записи = []
            } else if записи.startIndex >= 256 && записи.startIndex >= записи.count {
                записи = ArraySlice(Array(записи))
            }
            ожидается = false
        }
        граница = сектор
        return true
    }

    mutating func передать() -> Data? {
        guard граница != nil, !ожидается, let запись = записи.first else { return nil }
        ожидается = true
        return запись
    }
}
