// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Social
@MainActor func часть15720(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Social.SLRequestMethod.DELETE()", { SLRequestMethod.DELETE } as @Sendable () -> SLRequestMethod)
    } else {
        try обработать("Social.SLRequestMethod.DELETE()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Social.SLRequestMethod.rawValue(SLRequestMethod)", { $0.rawValue } as @Sendable (SLRequestMethod) -> Int)
    } else {
        try обработать("Social.SLRequestMethod.rawValue(SLRequestMethod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть15723(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Social.SLRequestMethod.init(rawValue:Int)", { SLRequestMethod(rawValue: $0) } as @Sendable (Int) -> SLRequestMethod?)
    } else {
        try обработать("Social.SLRequestMethod.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Social.SLRequestMethod.rawValue(SLRequestMethod)", { $0.rawValue } as @Sendable (SLRequestMethod) -> Int)
    } else {
        try обработать("Social.SLRequestMethod.rawValue(SLRequestMethod)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
