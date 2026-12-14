import Foundation
import Virtualization

// Среда предоставляет гостю ещё одну страницу перед подключением VirtIO.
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
        if хвост.contains(where: { $0 != 0 }) {
            guard хвост[8..<16].contains(where: { $0 != 0 }) else { throw CocoaError(.fileReadCorruptFile) }
            try файл.truncate(atOffset: размер + 4096)
            try файл.synchronize()
        }
        try файл.close()
        let диск = try VZDiskImageStorageDeviceAttachment(url: путь, readOnly: false,
            cachingMode: .automatic, synchronizationMode: .full)
        устройство = VZVirtioBlockDeviceConfiguration(attachment: диск)
    }
}
