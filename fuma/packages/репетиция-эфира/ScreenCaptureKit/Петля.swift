import Darwin
import Foundation
import Compression

// Два связанных сокета для локальной проверки без внешнего адресата.
@available(macOS 26, *)
final class ПетляЭфира: Sendable {
    private final class Сокет: Sendable {
        let fd: Int32
        init() throws {
            let номер = socket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)
            guard номер >= 0 else { throw POSIXError(.ENOTSOCK) }
            fd = номер
        }
        deinit { close(fd) }

        func привязать() throws -> sockaddr_in {
            var адрес = sockaddr_in()
            var длина = socklen_t(MemoryLayout<sockaddr_in>.size)
            адрес.sin_len = UInt8(длина)
            адрес.sin_family = sa_family_t(AF_INET)
            адрес.sin_addr.s_addr = UInt32(INADDR_LOOPBACK).bigEndian
            try withUnsafeMutablePointer(to: &адрес) { p in
                try p.withMemoryRebound(to: sockaddr.self, capacity: 1) { a in
                    guard bind(fd, a, длина) == 0, getsockname(fd, a, &длина) == 0 else {
                        throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
                    }
                }
            }
            return адрес
        }

        func связать(_ адрес: sockaddr_in) throws {
            try withUnsafePointer(to: адрес) { p in
                try p.withMemoryRebound(to: sockaddr.self, capacity: 1) { a in
                    guard connect(fd, a, socklen_t(адрес.sin_len)) == 0 else {
                        throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
                    }
                }
            }
        }
    }

    private let передатчик: Сокет
    private let получатель: Сокет

    // Максимум полезной нагрузки UDP/IPv4 без опций на локальной петле.
    static let ёмкостьIPv4 = 65535 - 20 - 8

    init() throws {
        передатчик = try Сокет()
        var предел = Int32(Self.ёмкостьIPv4)
        guard setsockopt(передатчик.fd, SOL_SOCKET, SO_SNDBUF, &предел, socklen_t(MemoryLayout<Int32>.size)) == 0
        else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        получатель = try Сокет()
        let от = try передатчик.привязать()
        let до = try получатель.привязать()
        try получатель.связать(от)
        try передатчик.связать(до)
    }

    func подготовить(_ части: Фрагменты, данные: Data, начало: Int64) throws -> Data {
        let блок = try части.кодировать(данные, начало)
        return try подготовитьБлок(части, блок)
    }

    func подготовитьБлок(_ части: Фрагменты, _ блок: Data) throws -> Data {
        guard !блок.isEmpty, части.ёмкость > 24 else { throw POSIXError(.EINVAL) }
        let число = (блок.count - 1) / части.ёмкость + 1
        let адреса = число * MemoryLayout<sockaddr_storage>.stride
        guard var нужно = Int32(exactly: блок.count + адреса) else { throw POSIXError(.EMSGSIZE) }
        func доступно() throws -> Int32 {
            var размер: Int32 = 0
            var длина = socklen_t(MemoryLayout<Int32>.size)
            guard getsockopt(получатель.fd, SOL_SOCKET, SO_RCVBUF, &размер, &длина) == 0 else {
                throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
            }
            return размер
        }
        if try доступно() < нужно {
            guard setsockopt(получатель.fd, SOL_SOCKET, SO_RCVBUF, &нужно, socklen_t(MemoryLayout<Int32>.size)) == 0 else {
                throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
            }
            guard try доступно() >= нужно else { throw POSIXError(.ENOBUFS) }
        }
        return блок
    }

    static func кодировать(_ данные: Data, _ начало: Int64) throws -> Data {
        var пакет = withUnsafeBytes(of: начало.bigEndian) { Data($0) }
        пакет.append(try (данные as NSData).compressed(using: .lz4) as Data)
        return пакет
    }

    func отправить(_ данные: Data) throws -> ГоловаЭфира.Ответ {
        let n = данные.withUnsafeBytes { send(передатчик.fd, $0.baseAddress, $0.count, MSG_DONTWAIT) }
        guard n >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        return n == данные.count ? .принято : .частично
    }

    func датаграмма(_ ожиданиеМС: Int32) throws -> Data {
        guard ожиданиеМС >= 0 else { throw POSIXError(.EINVAL) }
        var запрос = pollfd(fd: получатель.fd, events: Int16(POLLIN), revents: 0)
        let готово = poll(&запрос, 1, ожиданиеМС)
        guard готово >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        guard готово > 0 else { throw POSIXError(.ETIMEDOUT) }
        var пакет = Data(count: 65535)
        let n = пакет.withUnsafeMutableBytes { recv(получатель.fd, $0.baseAddress, $0.count, MSG_DONTWAIT) }
        guard n >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        пакет.count = n
        return пакет
    }

    func прочитать(байтов: Int, ожиданиеМС: Int32) throws -> (начало: Int64, данные: Data, размер: Int) {
        try Self.раскрыть(датаграмма(ожиданиеМС), байтов: байтов)
    }

    static func раскрыть(_ пакет: Data, байтов: Int) throws -> (начало: Int64, данные: Data, размер: Int) {
        guard байтов > 0, байтов < Int.max else { throw POSIXError(.EINVAL) }
        let n = пакет.count
        guard n > 8 else { throw POSIXError(.EBADMSG) }
        let начало = пакет.withUnsafeBytes { Int64(bigEndian: $0.loadUnaligned(as: Int64.self)) }
        var данные = Data(count: байтов + 1)
        let длина = данные.withUnsafeMutableBytes { выход in
            пакет.withUnsafeBytes { вход in
                guard let цель = выход.bindMemory(to: UInt8.self).baseAddress,
                      let источник = вход.bindMemory(to: UInt8.self).baseAddress else { return 0 }
                return compression_decode_buffer(цель, выход.count, источник + 8, n - 8, nil, COMPRESSION_LZ4)
            }
        }
        guard длина == байтов else { throw POSIXError(.EBADMSG) }
        данные.count = байтов
        return (начало, данные, n)
    }
}

@available(macOS 26, *)
extension ПетляЭфира {
    struct Фрагменты: Sendable {
        let порция, стык: ВыпускЭфира
        let ёмкость: Int
        let пределБлока: Int64

        func кодировать(_ данные: Data, _ начало: Int64) throws -> Data {
            try упаковать(ПетляЭфира.кодировать(данные, начало))
        }

        func упаковать(_ пакет: Data) throws -> Data {
            var блок = Data()
            for часть in try разделить(пакет) {
                блок.append(часть)
            }
            return блок
        }

        func разделить(_ пакет: Data) throws -> [Data] {
            guard пакет.count > 8, ёмкость > 24 else { throw POSIXError(.EINVAL) }
            let всего = пакет.count - 8
            guard всего <= пределБлока else { throw POSIXError(.EMSGSIZE) }
            var от = 0
            var части = [Data]()
            while от < всего {
                let до: Int = try порция.исполнить(JSONEncoder().encode([от, всего, ёмкость - 24]))
                guard до > от, до <= всего else { throw POSIXError(.EINVAL) }
                var часть = Data(пакет.prefix(8))
                for поле in [всего, от] {
                    withUnsafeBytes(of: Int64(поле).bigEndian) { часть.append(contentsOf: $0) }
                }
                часть.append(пакет.subdata(in: (от + 8)..<(до + 8)))
                части.append(часть)
                от = до
            }
            return части
        }
    }

    func отправитьЧасти(_ блок: Data, ёмкость: Int) throws -> ГоловаЭфира.Ответ {
        guard ёмкость > 24, !блок.isEmpty else { throw POSIXError(.EINVAL) }
        return try блок.withUnsafeBytes { байты in
            var от = 0
            while от < байты.count {
                let размер = min(ёмкость, байты.count - от)
                let n = send(передатчик.fd, байты.baseAddress?.advanced(by: от), размер, MSG_DONTWAIT)
                if n < 0 && от == 0 { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
                guard n == размер else { return .частично }
                от += размер
            }
            return .принято
        }
    }

    func собрать(_ графы: Фрагменты, метка: Int64, байтов: Int, ожиданиеМС: Int32) throws -> Data {
        guard байтов > 0 else { throw POSIXError(.EINVAL) }
        return try Self.раскрыть(собратьПакет(графы, метка: метка, ожиданиеМС: ожиданиеМС), байтов: байтов).данные
    }

    func собратьПакет(_ графы: Фрагменты, метка: Int64, ожиданиеМС: Int32) throws -> Data {
        guard ожиданиеМС > 0 else { throw POSIXError(.EINVAL) }
        let срок = ContinuousClock.now + .milliseconds(ожиданиеМС)
        var пакет = withUnsafeBytes(of: метка.bigEndian) { Data($0) }
        var размер: Int64?
        repeat {
            let остаток = ContinuousClock.now.duration(to: срок).components
            let мс = остаток.seconds * 1000 + остаток.attoseconds / 1_000_000_000_000_000
            guard мс >= 0 else { throw POSIXError(.ETIMEDOUT) }
            let часть = try датаграмма(Int32(мс))
            guard часть.count > 24, часть.count <= графы.ёмкость else { throw POSIXError(.EBADMSG) }
            let поля = часть.withUnsafeBytes { p in
                [0,8,16].map { Int64(bigEndian: p.loadUnaligned(fromByteOffset: $0, as: Int64.self)) }
            }
            let всего = размер ?? поля[1]
            guard всего <= графы.пределБлока else { throw POSIXError(.EMSGSIZE) }
            let от = Int64(пакет.count - 8)
            let длина = Int64(часть.count - 24)
            let вход = [метка, всего, от] + поля + [длина]
            let край: Int64 = try графы.стык.исполнить(JSONEncoder().encode(вход))
            guard край > от, край - от == длина else { throw POSIXError(.EBADMSG) }
            размер = всего
            пакет.append(часть.dropFirst(24))
        } while Int64(пакет.count - 8) != размер
        return пакет
    }
}
