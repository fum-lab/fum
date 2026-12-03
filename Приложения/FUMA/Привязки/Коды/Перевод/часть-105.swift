// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import IdentityDocumentServices
@MainActor func часть9324(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IdentityDocumentServices.IdentityDocumentPresentmentError.Code.cancelled()", { IdentityDocumentPresentmentError.Code.cancelled } as @Sendable () -> IdentityDocumentPresentmentError.Code)
    } else {
        try обработать("IdentityDocumentServices.IdentityDocumentPresentmentError.Code.cancelled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IdentityDocumentServices.IdentityDocumentPresentmentError.Code.rawValue(IdentityDocumentPresentmentError.Code)", { $0.rawValue } as @Sendable (IdentityDocumentPresentmentError.Code) -> Int)
    } else {
        try обработать("IdentityDocumentServices.IdentityDocumentPresentmentError.Code.rawValue(IdentityDocumentPresentmentError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть9327(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IdentityDocumentServices.IdentityDocumentPresentmentError.Code.init(rawValue:Int)", { IdentityDocumentPresentmentError.Code(rawValue: $0) } as @Sendable (Int) -> IdentityDocumentPresentmentError.Code?)
    } else {
        try обработать("IdentityDocumentServices.IdentityDocumentPresentmentError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "IdentityDocumentServices.IdentityDocumentPresentmentError.Code.rawValue(IdentityDocumentPresentmentError.Code)", { $0.rawValue } as @Sendable (IdentityDocumentPresentmentError.Code) -> Int)
    } else {
        try обработать("IdentityDocumentServices.IdentityDocumentPresentmentError.Code.rawValue(IdentityDocumentPresentmentError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
