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

    init() throws {
        передатчик = try Сокет()
        получатель = try Сокет()
        let от = try передатчик.привязать()
        let до = try получатель.привязать()
        try получатель.связать(от)
        try передатчик.связать(до)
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

    func прочитать(байтов: Int, ожиданиеМС: Int32) throws -> (начало: Int64, данные: Data, размер: Int) {
        guard байтов > 0, байтов < Int.max else { throw POSIXError(.EINVAL) }
        guard ожиданиеМС >= 0 else { throw POSIXError(.EINVAL) }
        var запрос = pollfd(fd: получатель.fd, events: Int16(POLLIN), revents: 0)
        let готово = poll(&запрос, 1, ожиданиеМС)
        guard готово >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        guard готово > 0 else { throw POSIXError(.ETIMEDOUT) }
        var пакет = Data(count: 65535)
        let n = пакет.withUnsafeMutableBytes { recv(получатель.fd, $0.baseAddress, $0.count, MSG_DONTWAIT) }
        guard n >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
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
