import Darwin
import Foundation

package struct ХранилищеСнимка {
    package static let пределБайтов = ИсторияДиспетчера.пределБайтов
    private let путь: String

    package init(путь: String) throws {
        guard путь.hasPrefix("/"), !путь.hasSuffix("/"), !путь.utf8.contains(0)
        else { throw Отказ.недопустимыйФайл }
        self.путь = путь
    }

    package func прочитать() throws -> Планировщик {
        try подБлокировкой { try загрузить() }
    }

    package func создать(политика: Политика) throws -> Планировщик {
        try подБлокировкой {
            var сведенияОФайле = stat()
            guard lstat(путь, &сведенияОФайле) == -1, errno == ENOENT else { throw Отказ.недопустимыйФайл }
            let снимок = Планировщик(политика: политика)
            try записать(снимок)
            return снимок
        }
    }

    package func применить(_ вызов: СистемныйВызов, поколение: UInt64,
                           кореньДиалога: String? = nil) throws -> Планировщик {
        try подБлокировкой {
            let текущий = try загрузить()
            if let кореньДиалога { try текущий.проверитьАрхивДиалога(вызов, корень: кореньДиалога) }
            let снимок = try текущий.применить(вызов, поколение: поколение)
            try записать(снимок)
            return снимок
        }
    }

    private func подБлокировкой<T>(_ действие: () throws -> T) throws -> T {
        let замок = open(путь + ".lock", O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK, 0o600)
        guard замок >= 0 else { throw Отказ.недопустимыйФайл }
        defer { _ = close(замок) }
        try proveritjFajl(замок)
        guard flock(замок, LOCK_EX | LOCK_NB) == 0 else { throw Отказ.занято }
        return try действие()
    }

    private func загрузить() throws -> Планировщик {
        let файл = open(путь, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
        guard файл >= 0 else { throw Отказ.недопустимыйФайл }
        let читатель = FileHandle(fileDescriptor: файл, closeOnDealloc: true)
        defer { try? читатель.close() }
        try proveritjFajl(файл)
        let байты = try Self.прочитатьОграниченно(читатель)
        let снимок = try JSONDecoder().decode(Планировщик.self, from: байты)
        try снимок.проверитьСнимок()
        return снимок
    }

    package static func прочитатьОграниченно(_ читатель: FileHandle) throws -> Data {
        var результат = Data()
        while let байты = try читатель.read(upToCount: min(64 * 1024, пределБайтов + 1 - результат.count)),
              !байты.isEmpty {
            результат.append(байты)
            guard результат.count <= пределБайтов else { throw Отказ.превышенПредел }
        }
        return результат
    }

    private func proveritjFajl(_ дескриптор: Int32) throws {
        var данные = stat()
        guard fstat(дескриптор, &данные) == 0, данные.st_mode & S_IFMT == S_IFREG,
              данные.st_uid == getuid(), данные.st_mode & 0o077 == 0
        else { throw Отказ.недопустимыйФайл }
    }

    private func записать(_ снимок: Планировщик) throws {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        let байты = try кодировщик.encode(снимок) + Data([10])
        guard байты.count <= Self.пределБайтов else { throw Отказ.превышенПредел }
        var путьКопии = Array((путь + ".XXXXXX").utf8CString)
        let файл = mkstemp(&путьКопии)
        guard файл >= 0 else { throw Отказ.недопустимыйФайл }
        let запись = FileHandle(fileDescriptor: файл, closeOnDealloc: true)
        let копия = String(decoding: путьКопии.dropLast().map(UInt8.init(bitPattern:)), as: UTF8.self)
        var опубликовано = false
        defer {
            try? запись.close()
            if !опубликовано { _ = unlink(копия) }
        }
        try запись.write(contentsOf: байты)
        try запись.synchronize()
        try запись.close()
        guard rename(копия, путь) == 0 else { throw Отказ.недопустимыйФайл }
        опубликовано = true
    }
}
