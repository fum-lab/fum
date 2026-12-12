#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif
import Foundation
import FUMStructuringOperatorMemory

enum ФайловыйПеренос {
    private static let размер = ПробаПереносаСтраницы.размерБлока
    private static let длинаОбраза = размер * ПробаПереносаСтраницы.числоБлоков

    private enum Точка: String {
        case копия
        case обрывКаталога = "обрыв-каталога"
        case публикация
        case обрывРезерва = "обрыв-резерва"
        case переиспользование
        case ранняяПерезапись = "ранняя-перезапись"
    }

    static func выполнить(_ аргументы: [String]) throws {
        guard аргументы.count == 4, аргументы[2].hasPrefix("/") else {
            throw CocoaError(.fileReadInvalidFileName)
        }
        let путь = аргументы[2]
        let проба = ПробаПереносаСтраницы()
        switch аргументы[1] {
        case "прервать":
            guard let точка = Точка(rawValue: аргументы[3]) else { throw CocoaError(.fileWriteUnknown) }
            try записать(путь, проба: проба, точка: точка)
        case "открыть":
            let слоты: [Int]
            switch аргументы[3] {
            case "все": слоты = [0, 1]
            case "новый": слоты = [1]
            case "резерв": слоты = [0]
            default: throw CocoaError(.fileReadInvalidFileName)
            }
            let файл = try открыть(путь, флаги: O_RDONLY)
            defer { try? файл.close() }
            guard try файл.seekToEnd() == UInt64(длинаОбраза) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            let результат = try проба.восстановить(слоты: слоты) { блок in
                try файл.seek(toOffset: UInt64(блок * размер))
                guard let данные = try файл.read(upToCount: размер), данные.count == размер else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                // Нулевые байты дополняют только слоты каталога.
                return блок < 2 ? Data(данные.prefix { $0 != 0 }) : данные
            }
            guard let результат, результат.страницы == проба.ожидаемые else { exit(EXIT_FAILURE) }
            print(результат.поколение)
        default:
            throw CocoaError(.fileReadInvalidFileName)
        }
    }

    private static func открыть(_ путь: String, флаги: Int32) throws -> FileHandle {
        let дескриптор = open(путь, флаги | O_NOFOLLOW | O_CLOEXEC | O_NONBLOCK, 0o600)
        guard дескриптор >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        let файл = FileHandle(fileDescriptor: дескриптор, closeOnDealloc: true)
        var сведения = stat()
        guard fstat(дескриптор, &сведения) == 0, сведения.st_mode & S_IFMT == S_IFREG else {
            throw CocoaError(.fileReadUnsupportedScheme)
        }
        return файл
    }

    private static func записать(_ путь: String, проба: ПробаПереносаСтраницы, точка: Точка) throws -> Never {
        let старый = try проба.каталог(1, блокОбщейСтраницы: 4)
        let новый = try проба.каталог(2, блокОбщейСтраницы: 5)
        guard старый.count <= размер, новый.count <= размер else { throw CocoaError(.fileWriteOutOfSpace) }
        let файл = try открыть(путь, флаги: O_WRONLY | O_CREAT | O_EXCL)
        try файл.truncate(atOffset: UInt64(длинаОбраза))

        func положить(_ данные: Data, в блок: Int) throws {
            try файл.seek(toOffset: UInt64(блок * размер))
            try файл.write(contentsOf: данные)
        }

        func каталог(_ данные: Data) -> Data {
            данные + Data(repeating: 0, count: размер - данные.count)
        }

        try положить(каталог(старый), в: 0)
        try положить(проба.до, в: 2)
        try положить(проба.после, в: 3)
        try положить(проба.общиеДанные, в: 4)
        try файл.synchronize()

        let новаяНагрузка = Data(repeating: 0x44, count: размер)
        if точка == .ранняяПерезапись {
            try положить(новаяНагрузка, в: 4)
            try файл.synchronize()
            _exit(75)
        }

        try положить(проба.общиеДанные, в: 5)
        try файл.synchronize()
        if точка == .копия { _exit(75) }

        if точка == .обрывКаталога {
            try положить(Data(новый.prefix(новый.count / 2)), в: 1)
            try файл.synchronize()
            _exit(75)
        }
        try положить(каталог(новый), в: 1)
        try файл.synchronize()
        if точка == .публикация { _exit(75) }

        if точка == .обрывРезерва {
            // Половина нового каталога поверх прежнего каталога.
            try положить(Data(новый.prefix(новый.count / 2)), в: 0)
            try файл.synchronize()
            _exit(75)
        }
        try положить(каталог(новый), в: 0)
        try файл.synchronize()
        try положить(новаяНагрузка, в: 4)
        try файл.synchronize()
        _exit(75)
    }
}
