// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
@MainActor func часть0(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(fileReferenceLiteralResourceName:String)", { name in guard !name.isEmpty, !name.utf8.contains(0), Bundle.main.url(forResource: name, withExtension: nil) != nil else { throw NSError(domain: "FUMA.Bundle", code: 1) }; return ({ URL(fileReferenceLiteralResourceName: $0) } as @Sendable (String) -> URL)(name) } as @Sendable (String) throws -> URL)
    } else {
        try обработать("Foundation.URL.init(fileReferenceLiteralResourceName:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(fileReferenceLiteralResourceName:String)", { name in guard !name.isEmpty, !name.utf8.contains(0), Bundle.main.url(forResource: name, withExtension: nil) != nil else { throw NSError(domain: "FUMA.Bundle", code: 1) }; return ({ URL(fileReferenceLiteralResourceName: $0) } as @Sendable (String) -> URL)(name) } as @Sendable (String) throws -> URL)
    } else {
        try обработать("Foundation.URL.init(fileReferenceLiteralResourceName:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(fileReferenceLiteralResourceName:String)", { name in guard !name.isEmpty, !name.utf8.contains(0), Bundle.main.url(forResource: name, withExtension: nil) != nil else { throw NSError(domain: "FUMA.Bundle", code: 1) }; return ({ URL(fileReferenceLiteralResourceName: $0) } as @Sendable (String) -> URL)(name) } as @Sendable (String) throws -> URL)
    } else {
        try обработать("Foundation.URL.init(fileReferenceLiteralResourceName:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(fileReferenceLiteralResourceName:String)", { name in guard !name.isEmpty, !name.utf8.contains(0), Bundle.main.url(forResource: name, withExtension: nil) != nil else { throw NSError(domain: "FUMA.Bundle", code: 1) }; return ({ URL(fileReferenceLiteralResourceName: $0) } as @Sendable (String) -> URL)(name) } as @Sendable (String) throws -> URL)
    } else {
        try обработать("Foundation.URL.init(fileReferenceLiteralResourceName:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.isFileURL(URL)", { $0.isFileURL } as @Sendable (URL) -> Bool)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.checkResourceIsReachable(URL) throws", { try $0.checkResourceIsReachable() } as @Sendable (URL) throws -> Bool)
    } else {
        try обработать("Foundation.URL.checkResourceIsReachable(URL) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    try выполнить(&память, "Foundation.URL.path(URL,Bool)", { $0.path(percentEncoded: $1) } as @Sendable (URL, Bool) -> String)
    try выполнить(&память, "Foundation.URL.lastPathComponent(URL)", { $0.lastPathComponent } as @Sendable (URL) -> String)
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.init(fileReferenceLiteralResourceName:String)", { name in guard !name.isEmpty, !name.utf8.contains(0), Bundle.main.url(forResource: name, withExtension: nil) != nil else { throw NSError(domain: "FUMA.Bundle", code: 1) }; return ({ URL(fileReferenceLiteralResourceName: $0) } as @Sendable (String) -> URL)(name) } as @Sendable (String) throws -> URL)
    } else {
        try обработать("Foundation.URL.init(fileReferenceLiteralResourceName:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.==(URL,URL)", { $0 == $1 } as @Sendable (URL, URL) -> Bool)
    } else {
        try обработать("Foundation.URL.==(URL,URL)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.fileSizeKey()", { URLResourceKey.fileSizeKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.fileSizeKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceKey.isRegularFileKey()", { URLResourceKey.isRegularFileKey } as @Sendable () -> URLResourceKey)
    } else {
        try обработать("Foundation.URLResourceKey.isRegularFileKey()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "FUMA.Set.fromArray([URLResourceKey])", { Set($0) } as @Sendable ([URLResourceKey]) -> Set<URLResourceKey>)
    } else {
        try обработать("FUMA.Set.fromArray([URLResourceKey])") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URL.resourceValues(URL,Set<URLResourceKey>) throws", { try $0.resourceValues(forKeys: $1) } as @MainActor @Sendable (URL, Set<URLResourceKey>) throws -> URLResourceValues)
    } else {
        try обработать("Foundation.URL.resourceValues(URL,Set<URLResourceKey>) throws") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.isRegularFile(URLResourceValues)", { $0.isRegularFile } as @MainActor @Sendable (URLResourceValues) -> Bool?)
    } else {
        try обработать("Foundation.URLResourceValues.isRegularFile(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Foundation.URLResourceValues.fileSize(URLResourceValues)", { $0.fileSize } as @MainActor @Sendable (URLResourceValues) -> Int?)
    } else {
        try обработать("Foundation.URLResourceValues.fileSize(URLResourceValues)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
