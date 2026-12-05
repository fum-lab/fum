// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationEssentials

extension КаталогAPI {
    mutating func `подключитьURLComponentsLinux`() {
        часть0()
    }

    private mutating func часть0() {
        добавитьИзменение("FoundationEssentials.URL.append(URL,component:String,directoryHint:URL.DirectoryHint) mutating", "Void", "{ $0.append(component: $1, directoryHint: $2) } as @Sendable (inout URL, String, URL.DirectoryHint) -> Void", { $0.append(component: $1, directoryHint: $2) } as @Sendable (inout URL, String, URL.DirectoryHint) -> Void)
        добавитьИзменение("FoundationEssentials.URL.append(URL,path:String,directoryHint:URL.DirectoryHint) mutating", "Void", "{ $0.append(path: $1, directoryHint: $2) } as @Sendable (inout URL, String, URL.DirectoryHint) -> Void", { $0.append(path: $1, directoryHint: $2) } as @Sendable (inout URL, String, URL.DirectoryHint) -> Void)
        добавить("FoundationEssentials.URL.appending(URL,component:String,directoryHint:URL.DirectoryHint)", "URL", "{ $0.appending(component: $1, directoryHint: $2) } as @Sendable (URL, String, URL.DirectoryHint) -> URL", { $0.appending(component: $1, directoryHint: $2) } as @Sendable (URL, String, URL.DirectoryHint) -> URL)
        добавить("FoundationEssentials.URL.appending(URL,path:String,directoryHint:URL.DirectoryHint)", "URL", "{ $0.appending(path: $1, directoryHint: $2) } as @Sendable (URL, String, URL.DirectoryHint) -> URL", { $0.appending(path: $1, directoryHint: $2) } as @Sendable (URL, String, URL.DirectoryHint) -> URL)
        добавитьИзменение("FoundationEssentials.URLComponents.port(URLComponents,Int?) set", "Void", "{ if let value = $1, value < 0 { throw POSIXError(.ERANGE) }; $0.port = $1 } as @Sendable (inout URLComponents, Int?) throws -> Void", { if let value = $1, value < 0 { throw POSIXError(.ERANGE) }; $0.port = $1 } as @Sendable (inout URLComponents, Int?) throws -> Void)
        добавитьИзменение("FoundationEssentials.URLComponents.scheme(URLComponents,String?) set", "Void", "{ if let value = $1 { let letter = { (byte: UInt8) in (65...90).contains(byte) || (97...122).contains(byte) }; guard let first = value.utf8.first, letter(first), value.utf8.dropFirst().allSatisfy({ letter($0) || (48...57).contains($0) || [43, 45, 46].contains($0) }) else { throw POSIXError(.EINVAL) } }; $0.scheme = $1 } as @Sendable (inout URLComponents, String?) throws -> Void", { if let value = $1 { let letter = { (byte: UInt8) in (65...90).contains(byte) || (97...122).contains(byte) }; guard let first = value.utf8.first, letter(first), value.utf8.dropFirst().allSatisfy({ letter($0) || (48...57).contains($0) || [43, 45, 46].contains($0) }) else { throw POSIXError(.EINVAL) } }; $0.scheme = $1 } as @Sendable (inout URLComponents, String?) throws -> Void)
    }
}
