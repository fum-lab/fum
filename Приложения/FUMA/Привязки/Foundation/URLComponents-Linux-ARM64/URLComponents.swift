// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationEssentials

extension КаталогAPI {
    mutating func `подключитьURLComponentsLinux`() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("FoundationEssentials.URL.absoluteString(URL)", "String", "{ $0.absoluteString } as @Sendable (URL) -> String", { $0.absoluteString } as @Sendable (URL) -> String)
        добавить("FoundationEssentials.URL.absoluteURL(URL)", "URL", "{ $0.absoluteURL } as @Sendable (URL) -> URL", { $0.absoluteURL } as @Sendable (URL) -> URL)
        добавитьИзменение("FoundationEssentials.URL.append(URL,[URLQueryItem]) mutating", "Void", "{ $0.append(queryItems: $1) } as @Sendable (inout URL, [URLQueryItem]) -> Void", { $0.append(queryItems: $1) } as @Sendable (inout URL, [URLQueryItem]) -> Void)
        добавить("FoundationEssentials.URL.appending(URL,[URLQueryItem])", "URL", "{ $0.appending(queryItems: $1) } as @Sendable (URL, [URLQueryItem]) -> URL", { $0.appending(queryItems: $1) } as @Sendable (URL, [URLQueryItem]) -> URL)
        добавить("FoundationEssentials.URL.baseURL(URL)", "URL?", "{ $0.baseURL } as @Sendable (URL) -> URL?", { $0.baseURL } as @Sendable (URL) -> URL?)
        добавить("FoundationEssentials.URL.fragment(URL,Bool)", "String?", "{ $0.fragment(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", { $0.fragment(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
        добавить("FoundationEssentials.URL.hasDirectoryPath(URL)", "Bool", "{ $0.hasDirectoryPath } as @Sendable (URL) -> Bool", { $0.hasDirectoryPath } as @Sendable (URL) -> Bool)
        добавить("FoundationEssentials.URL.host(URL,Bool)", "String?", "{ $0.host(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", { $0.host(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
        добавить("FoundationEssentials.URL.init(string:String)", "URL?", "{ URL(string: $0) } as @Sendable (String) -> URL?", { URL(string: $0) } as @Sendable (String) -> URL?)
        добавить("FoundationEssentials.URL.init(string:String,encodingInvalidCharacters:Bool)", "URL?", "{ URL(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URL?", { URL(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URL?)
        добавить("FoundationEssentials.URL.init(string:String,relativeTo:URL?)", "URL?", "{ URL(string: $0, relativeTo: $1) } as @Sendable (String, URL?) -> URL?", { URL(string: $0, relativeTo: $1) } as @Sendable (String, URL?) -> URL?)
        добавить("FoundationEssentials.URL.isFileURL(URL)", "Bool", "{ $0.isFileURL } as @Sendable (URL) -> Bool", { $0.isFileURL } as @Sendable (URL) -> Bool)
        добавить("FoundationEssentials.URL.lastPathComponent(URL)", "String", "{ $0.lastPathComponent } as @Sendable (URL) -> String", { $0.lastPathComponent } as @Sendable (URL) -> String)
        добавить("FoundationEssentials.URL.password(URL,Bool)", "String?", "{ $0.password(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", { $0.password(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
        добавить("FoundationEssentials.URL.path(URL,Bool)", "String", "{ $0.path(percentEncoded: $1) } as @Sendable (URL, Bool) -> String", { $0.path(percentEncoded: $1) } as @Sendable (URL, Bool) -> String)
        добавить("FoundationEssentials.URL.pathComponents(URL)", "[String]", "{ $0.pathComponents } as @Sendable (URL) -> [String]", { $0.pathComponents } as @Sendable (URL) -> [String])
        добавить("FoundationEssentials.URL.pathExtension(URL)", "String", "{ $0.pathExtension } as @Sendable (URL) -> String", { $0.pathExtension } as @Sendable (URL) -> String)
        добавить("FoundationEssentials.URL.port(URL)", "Int?", "{ $0.port } as @Sendable (URL) -> Int?", { $0.port } as @Sendable (URL) -> Int?)
        добавить("FoundationEssentials.URL.query(URL,Bool)", "String?", "{ $0.query(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", { $0.query(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
        добавить("FoundationEssentials.URL.relativePath(URL)", "String", "{ $0.relativePath } as @Sendable (URL) -> String", { $0.relativePath } as @Sendable (URL) -> String)
        добавить("FoundationEssentials.URL.relativeString(URL)", "String", "{ $0.relativeString } as @Sendable (URL) -> String", { $0.relativeString } as @Sendable (URL) -> String)
        добавить("FoundationEssentials.URL.scheme(URL)", "String?", "{ $0.scheme } as @Sendable (URL) -> String?", { $0.scheme } as @Sendable (URL) -> String?)
        добавить("FoundationEssentials.URL.user(URL,Bool)", "String?", "{ $0.user(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?", { $0.user(percentEncoded: $1) } as @Sendable (URL, Bool) -> String?)
        добавить("FoundationEssentials.URLComponents.!=(URLComponents,URLComponents)", "Bool", "{ $0 != $1 } as @Sendable (URLComponents, URLComponents) -> Bool", { $0 != $1 } as @Sendable (URLComponents, URLComponents) -> Bool)
        добавить("FoundationEssentials.URLComponents.==(URLComponents,URLComponents)", "Bool", "{ $0 == $1 } as @Sendable (URLComponents, URLComponents) -> Bool", { $0 == $1 } as @Sendable (URLComponents, URLComponents) -> Bool)
        добавить("FoundationEssentials.URLComponents.fragment(URLComponents)", "String?", "{ $0.fragment } as @Sendable (URLComponents) -> String?", { $0.fragment } as @Sendable (URLComponents) -> String?)
        добавитьИзменение("FoundationEssentials.URLComponents.fragment(URLComponents,String?) set", "Void", "{ $0.fragment = $1 } as @Sendable (inout URLComponents, String?) -> Void", { $0.fragment = $1 } as @Sendable (inout URLComponents, String?) -> Void)
        добавить("FoundationEssentials.URLComponents.host(URLComponents)", "String?", "{ $0.host } as @Sendable (URLComponents) -> String?", { $0.host } as @Sendable (URLComponents) -> String?)
        добавитьИзменение("FoundationEssentials.URLComponents.host(URLComponents,String?) set", "Void", "{ $0.host = $1 } as @Sendable (inout URLComponents, String?) -> Void", { $0.host = $1 } as @Sendable (inout URLComponents, String?) -> Void)
        добавить("FoundationEssentials.URLComponents.init()", "URLComponents", "{ URLComponents() } as @Sendable () -> URLComponents", { URLComponents() } as @Sendable () -> URLComponents)
        добавить("FoundationEssentials.URLComponents.init(string:String)", "URLComponents?", "{ URLComponents(string: $0) } as @Sendable (String) -> URLComponents?", { URLComponents(string: $0) } as @Sendable (String) -> URLComponents?)
        добавить("FoundationEssentials.URLComponents.init(string:String,encodingInvalidCharacters:Bool)", "URLComponents?", "{ URLComponents(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URLComponents?", { URLComponents(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URLComponents?)
        добавить("FoundationEssentials.URLComponents.init(url:URL,resolvingAgainstBaseURL:Bool)", "URLComponents?", "{ URLComponents(url: $0, resolvingAgainstBaseURL: $1) } as @Sendable (URL, Bool) -> URLComponents?", { URLComponents(url: $0, resolvingAgainstBaseURL: $1) } as @Sendable (URL, Bool) -> URLComponents?)
        добавить("FoundationEssentials.URLComponents.password(URLComponents)", "String?", "{ $0.password } as @Sendable (URLComponents) -> String?", { $0.password } as @Sendable (URLComponents) -> String?)
        добавитьИзменение("FoundationEssentials.URLComponents.password(URLComponents,String?) set", "Void", "{ $0.password = $1 } as @Sendable (inout URLComponents, String?) -> Void", { $0.password = $1 } as @Sendable (inout URLComponents, String?) -> Void)
        добавить("FoundationEssentials.URLComponents.path(URLComponents)", "String", "{ $0.path } as @Sendable (URLComponents) -> String", { $0.path } as @Sendable (URLComponents) -> String)
        добавитьИзменение("FoundationEssentials.URLComponents.path(URLComponents,String) set", "Void", "{ $0.path = $1 } as @Sendable (inout URLComponents, String) -> Void", { $0.path = $1 } as @Sendable (inout URLComponents, String) -> Void)
        добавить("FoundationEssentials.URLComponents.percentEncodedFragment(URLComponents)", "String?", "{ $0.percentEncodedFragment } as @Sendable (URLComponents) -> String?", { $0.percentEncodedFragment } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.percentEncodedPassword(URLComponents)", "String?", "{ $0.percentEncodedPassword } as @Sendable (URLComponents) -> String?", { $0.percentEncodedPassword } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.percentEncodedPath(URLComponents)", "String", "{ $0.percentEncodedPath } as @Sendable (URLComponents) -> String", { $0.percentEncodedPath } as @Sendable (URLComponents) -> String)
        добавить("FoundationEssentials.URLComponents.percentEncodedQuery(URLComponents)", "String?", "{ $0.percentEncodedQuery } as @Sendable (URLComponents) -> String?", { $0.percentEncodedQuery } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.percentEncodedUser(URLComponents)", "String?", "{ $0.percentEncodedUser } as @Sendable (URLComponents) -> String?", { $0.percentEncodedUser } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.port(URLComponents)", "Int?", "{ $0.port } as @Sendable (URLComponents) -> Int?", { $0.port } as @Sendable (URLComponents) -> Int?)
        добавитьИзменение("FoundationEssentials.URLComponents.port(URLComponents,Int?) set", "Void", "{ if let value = $1, value < 0 { throw POSIXError(.ERANGE) }; $0.port = $1 } as @Sendable (inout URLComponents, Int?) throws -> Void", { if let value = $1, value < 0 { throw POSIXError(.ERANGE) }; $0.port = $1 } as @Sendable (inout URLComponents, Int?) throws -> Void)
        добавить("FoundationEssentials.URLComponents.query(URLComponents)", "String?", "{ $0.query } as @Sendable (URLComponents) -> String?", { $0.query } as @Sendable (URLComponents) -> String?)
        добавитьИзменение("FoundationEssentials.URLComponents.query(URLComponents,String?) set", "Void", "{ $0.query = $1 } as @Sendable (inout URLComponents, String?) -> Void", { $0.query = $1 } as @Sendable (inout URLComponents, String?) -> Void)
        добавить("FoundationEssentials.URLComponents.queryItems(URLComponents)", "[URLQueryItem]?", "{ $0.queryItems } as @Sendable (URLComponents) -> [URLQueryItem]?", { $0.queryItems } as @Sendable (URLComponents) -> [URLQueryItem]?)
        добавитьИзменение("FoundationEssentials.URLComponents.queryItems(URLComponents,[URLQueryItem]?) set", "Void", "{ $0.queryItems = $1 } as @Sendable (inout URLComponents, [URLQueryItem]?) -> Void", { $0.queryItems = $1 } as @Sendable (inout URLComponents, [URLQueryItem]?) -> Void)
    }

    private mutating func часть48() {
        добавить("FoundationEssentials.URLComponents.scheme(URLComponents)", "String?", "{ $0.scheme } as @Sendable (URLComponents) -> String?", { $0.scheme } as @Sendable (URLComponents) -> String?)
        добавитьИзменение("FoundationEssentials.URLComponents.scheme(URLComponents,String?) set", "Void", "{ if let value = $1 { let letter = { (byte: UInt8) in (65...90).contains(byte) || (97...122).contains(byte) }; guard let first = value.utf8.first, letter(first), value.utf8.dropFirst().allSatisfy({ letter($0) || (48...57).contains($0) || [43, 45, 46].contains($0) }) else { throw POSIXError(.EINVAL) } }; $0.scheme = $1 } as @Sendable (inout URLComponents, String?) throws -> Void", { if let value = $1 { let letter = { (byte: UInt8) in (65...90).contains(byte) || (97...122).contains(byte) }; guard let first = value.utf8.first, letter(first), value.utf8.dropFirst().allSatisfy({ letter($0) || (48...57).contains($0) || [43, 45, 46].contains($0) }) else { throw POSIXError(.EINVAL) } }; $0.scheme = $1 } as @Sendable (inout URLComponents, String?) throws -> Void)
        добавить("FoundationEssentials.URLComponents.string(URLComponents)", "String?", "{ $0.string } as @Sendable (URLComponents) -> String?", { $0.string } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.url(URLComponents)", "URL?", "{ $0.url } as @Sendable (URLComponents) -> URL?", { $0.url } as @Sendable (URLComponents) -> URL?)
        добавить("FoundationEssentials.URLComponents.user(URLComponents)", "String?", "{ $0.user } as @Sendable (URLComponents) -> String?", { $0.user } as @Sendable (URLComponents) -> String?)
        добавитьИзменение("FoundationEssentials.URLComponents.user(URLComponents,String?) set", "Void", "{ $0.user = $1 } as @Sendable (inout URLComponents, String?) -> Void", { $0.user = $1 } as @Sendable (inout URLComponents, String?) -> Void)
        добавить("FoundationEssentials.URLQueryItem.!=(URLQueryItem,URLQueryItem)", "Bool", "{ $0 != $1 } as @Sendable (URLQueryItem, URLQueryItem) -> Bool", { $0 != $1 } as @Sendable (URLQueryItem, URLQueryItem) -> Bool)
        добавить("FoundationEssentials.URLQueryItem.==(URLQueryItem,URLQueryItem)", "Bool", "{ $0 == $1 } as @Sendable (URLQueryItem, URLQueryItem) -> Bool", { $0 == $1 } as @Sendable (URLQueryItem, URLQueryItem) -> Bool)
        добавить("FoundationEssentials.URLQueryItem.init(name:String,value:String?)", "URLQueryItem", "{ URLQueryItem(name: $0, value: $1) } as @Sendable (String, String?) -> URLQueryItem", { URLQueryItem(name: $0, value: $1) } as @Sendable (String, String?) -> URLQueryItem)
        добавить("FoundationEssentials.URLQueryItem.name(URLQueryItem)", "String", "{ $0.name } as @Sendable (URLQueryItem) -> String", { $0.name } as @Sendable (URLQueryItem) -> String)
        добавить("FoundationEssentials.URLQueryItem.value(URLQueryItem)", "String?", "{ $0.value } as @Sendable (URLQueryItem) -> String?", { $0.value } as @Sendable (URLQueryItem) -> String?)
    }
}
