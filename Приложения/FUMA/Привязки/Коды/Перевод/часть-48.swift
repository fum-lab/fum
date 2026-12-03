// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreFoundation
import Foundation
import Security
@MainActor func часть17688(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecAccessControlCreateFlags.init(rawValue:CoreFoundation.CFOptionFlags)", { SecAccessControlCreateFlags(rawValue: $0) } as @Sendable (CoreFoundation.CFOptionFlags) -> SecAccessControlCreateFlags)
    } else {
        try обработать("Security.SecAccessControlCreateFlags.init(rawValue:CoreFoundation.CFOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17742(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecKeyOperationType.init(rawValue:CoreFoundation.CFIndex)", { SecKeyOperationType(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> SecKeyOperationType?)
    } else {
        try обработать("Security.SecKeyOperationType.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть17778(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Security.SecQWACTLSBindingError.init(rawValue:CoreFoundation.CFIndex)", { SecQWACTLSBindingError(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> SecQWACTLSBindingError?)
    } else {
        try обработать("Security.SecQWACTLSBindingError.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
