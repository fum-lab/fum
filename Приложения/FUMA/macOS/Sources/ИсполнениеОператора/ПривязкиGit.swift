// @generated FUMA | Правьте fuma/packages/привязки-libgit2/определение.json.
#if FUMA_LIBGIT2
import CGit2
import Foundation

extension КаталогAPI {
    mutating func подключитьGit() {
        добавить("libgit2.version()", "String", #"""
{ () throws -> String in
    var a: Int32 = 0, b: Int32 = 0, c: Int32 = 0
    guard git_libgit2_version(&a, &b, &c) == 0 else { throw ПамятьAPI.Отказ.имя }
    return "\(a).\(b).\(c)"
} as @Sendable () throws -> String
"""#, { () throws -> String in
    var a: Int32 = 0, b: Int32 = 0, c: Int32 = 0
    guard git_libgit2_version(&a, &b, &c) == 0 else { throw ПамятьAPI.Отказ.имя }
    return "\(a).\(b).\(c)"
} as @Sendable () throws -> String, импорт: "CGit2")
        добавить("libgit2.blob([UInt8])", "String", #"""
{ (байты: [UInt8]) throws -> String in
    guard байты.count <= 4096 else { throw NSError(domain: "FUMA.libgit2", code: 1) }
    guard git_libgit2_init() > 0 else { throw NSError(domain: "FUMA.libgit2", code: 2) }
    defer { _ = git_libgit2_shutdown() }
    var oid = git_oid()
    let буфер: [UInt8] = байты.isEmpty ? [0] : байты
    let код = буфер.withUnsafeBytes { git_odb_hash(&oid, $0.baseAddress, байты.count, GIT_OBJECT_BLOB) }
    guard код == 0 else { throw NSError(domain: "FUMA.libgit2", code: 3) }
    var hex = [CChar](repeating: 0, count: 41)
    _ = git_oid_tostr(&hex, 41, &oid)
    return String(decoding: hex.dropLast().map { UInt8(bitPattern: $0) }, as: UTF8.self)
} as @Sendable ([UInt8]) throws -> String
"""#, { (байты: [UInt8]) throws -> String in
    guard байты.count <= 4096 else { throw NSError(domain: "FUMA.libgit2", code: 1) }
    guard git_libgit2_init() > 0 else { throw NSError(domain: "FUMA.libgit2", code: 2) }
    defer { _ = git_libgit2_shutdown() }
    var oid = git_oid()
    let буфер: [UInt8] = байты.isEmpty ? [0] : байты
    let код = буфер.withUnsafeBytes { git_odb_hash(&oid, $0.baseAddress, байты.count, GIT_OBJECT_BLOB) }
    guard код == 0 else { throw NSError(domain: "FUMA.libgit2", code: 3) }
    var hex = [CChar](repeating: 0, count: 41)
    _ = git_oid_tostr(&hex, 41, &oid)
    return String(decoding: hex.dropLast().map { UInt8(bitPattern: $0) }, as: UTF8.self)
} as @Sendable ([UInt8]) throws -> String, импорт: "CGit2")
    }
}
#endif
