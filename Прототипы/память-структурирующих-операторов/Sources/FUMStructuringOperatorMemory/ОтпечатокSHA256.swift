import Foundation
#if canImport(CryptoKit)
import CryptoKit
#elseif os(Linux)
import CLinuxGraph
#elseif os(Windows)
import CWindowsGraph
#endif

public func байтыSHA256(_ данные: Data) -> [UInt8] {
#if canImport(CryptoKit)
    return Array(SHA256.hash(data: данные))
#elseif os(Linux)
    var отпечаток = [UInt8](repeating: 0, count: Int(SHA256_DIGEST_LENGTH))
    let вычислено = данные.withUnsafeBytes { байты in
        fum_sha256(байты.bindMemory(to: UInt8.self).baseAddress, байты.count, &отпечаток)
    }
    precondition(вычислено != 0, "OpenSSL SHA-256")
    return отпечаток
#elseif os(Windows)
    var отпечаток = [UInt8](repeating: 0, count: 32)
    let вычислено = данные.withUnsafeBytes { байты in
        fum_windows_sha256(байты.bindMemory(to: UInt8.self).baseAddress, байты.count, &отпечаток)
    }
    precondition(вычислено != 0, "BCrypt SHA-256")
    return отпечаток
#endif
}
