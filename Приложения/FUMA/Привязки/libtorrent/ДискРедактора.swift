import Foundation
import Virtualization

// Среда предоставляет гостю разреженный резерв перед подключением VirtIO.
final class ДискРедактора {
    let устройство: VZVirtioBlockDeviceConfiguration

    init(_ путь: URL) throws {
        let номер = open(путь.path, O_RDWR | O_CLOEXEC | O_NOFOLLOW | O_EXLOCK | O_NONBLOCK)
        guard номер >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let файл = FileHandle(fileDescriptor: номер, closeOnDealloc: true)
        var сведения = stat()
        guard fstat(номер, &сведения) == 0, сведения.st_mode & S_IFMT == S_IFREG,
              сведения.st_nlink == 1, сведения.st_size >= 4096, сведения.st_size % 4096 == 0
        else { throw CocoaError(.fileReadCorruptFile) }
        let размер = UInt64(сведения.st_size)
        try файл.seek(toOffset: размер - 512)
        guard let хвост = try файл.read(upToCount: 512), хвост.count == 512 else {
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
        let полный = хвост.contains(where: { $0 != 0 })
        if полный && !хвост[8..<16].contains(where: { $0 != 0 }) { throw CocoaError(.fileReadCorruptFile) }
        if полный { индекс |= 4 }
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
    }
}
