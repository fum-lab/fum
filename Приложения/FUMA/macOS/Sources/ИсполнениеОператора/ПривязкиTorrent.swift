// @generated FUMA | Правьте fuma/packages/привязки-libtorrent/определение.json.
#if FUMA_LIBTORRENT
import CLT
import Foundation

extension КаталогAPI {
    mutating func подключитьTorrent() {
        добавить("libtorrent.infoHashes(String)", "[String:String]", #"""
{ (ссылка: String) throws -> [String: String] in
    var байты = [UInt8](repeating: 0, count: 52)
    let размер = ссылка.utf8.count
    let маска = ссылка.withCString { fum_lt_hashes($0, размер, &байты, 52) }
    guard (1...3).contains(маска) else {
        throw NSError(domain: "FUMA.libtorrent", code: Int(маска))
    }
    let цифры = Array("0123456789abcdef".utf8)
    func hex(_ часть: ArraySlice<UInt8>) -> String {
        String(decoding: часть.flatMap { [цифры[Int($0 >> 4)], цифры[Int($0 & 15)]] }, as: UTF8.self)
    }
    var результат = [String: String]()
    if маска & 1 != 0 { результат["v1"] = hex(байты[..<20]) }
    if маска & 2 != 0 { результат["v2"] = hex(байты[20...]) }
    return результат
} as @Sendable (String) throws -> [String: String]
"""#, { (ссылка: String) throws -> [String: String] in
    var байты = [UInt8](repeating: 0, count: 52)
    let размер = ссылка.utf8.count
    let маска = ссылка.withCString { fum_lt_hashes($0, размер, &байты, 52) }
    guard (1...3).contains(маска) else {
        throw NSError(domain: "FUMA.libtorrent", code: Int(маска))
    }
    let цифры = Array("0123456789abcdef".utf8)
    func hex(_ часть: ArraySlice<UInt8>) -> String {
        String(decoding: часть.flatMap { [цифры[Int($0 >> 4)], цифры[Int($0 & 15)]] }, as: UTF8.self)
    }
    var результат = [String: String]()
    if маска & 1 != 0 { результат["v1"] = hex(байты[..<20]) }
    if маска & 2 != 0 { результат["v2"] = hex(байты[20...]) }
    return результат
} as @Sendable (String) throws -> [String: String], импорт: "CLT")
    }
}
#endif
