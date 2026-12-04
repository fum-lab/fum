import Foundation
#if os(Linux)
import ГенераторOpenSSL
#else
import CryptoKit
#endif

enum ХешSDK {
    static func байты(_ данные: Data) -> [UInt8] {
        #if os(Linux)
        var отпечаток = [UInt8](repeating: 0, count: Int(SHA256_DIGEST_LENGTH))
        let вычислено = отпечаток.withUnsafeMutableBufferPointer { выход in
            данные.withUnsafeBytes { вход in
                SHA256(вход.bindMemory(to: UInt8.self).baseAddress, вход.count, выход.baseAddress) != nil
            }
        }
        precondition(вычислено, "OpenSSL не вычислил SHA-256")
        return отпечаток
        #else
        return Array(SHA256.hash(data: данные))
        #endif
    }
}
