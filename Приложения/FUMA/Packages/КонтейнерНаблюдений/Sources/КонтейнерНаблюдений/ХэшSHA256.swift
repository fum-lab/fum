import Foundation
#if os(Linux)
import CLinuxArchiveCrypto
import Glibc
#else
import CryptoKit
#endif

/// Обрабатывает фрагменты без накопления объекта. После завершения для следующего объекта создаётся новый контекст.
package struct ХэшSHA256: ~Copyable {
#if os(Linux)
    private let контекст: OpaquePointer

    package init() throws {
        guard let контекст = EVP_MD_CTX_new() else { throw ОшибкаКонтейнера.система(ENOMEM) }
        guard EVP_DigestInit_ex(контекст, EVP_sha256(), nil) == 1 else {
            EVP_MD_CTX_free(контекст)
            throw ОшибкаКонтейнера.система(EIO)
        }
        self.контекст = контекст
    }

    deinit { EVP_MD_CTX_free(контекст) }

    package mutating func добавить(_ данные: Data) throws {
        guard данные.withUnsafeBytes({ EVP_DigestUpdate(контекст, $0.baseAddress, $0.count) }) == 1
        else { throw ОшибкаКонтейнера.система(EIO) }
    }

    package mutating func завершить() throws -> Data {
        var байты = Data(count: 32)
        var длина: UInt32 = 0
        guard байты.withUnsafeMutableBytes({
            EVP_DigestFinal_ex(контекст, $0.bindMemory(to: UInt8.self).baseAddress, &длина)
        }) == 1, длина == 32 else { throw ОшибкаКонтейнера.система(EIO) }
        return байты
    }
#else
    private var контекст = SHA256()

    package init() throws {}

    package mutating func добавить(_ данные: Data) throws {
        контекст.update(data: данные)
    }

    package mutating func завершить() throws -> Data { Data(контекст.finalize()) }
#endif
}
