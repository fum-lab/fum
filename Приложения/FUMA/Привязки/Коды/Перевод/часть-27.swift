// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CFNetwork
import CoreFoundation
import Foundation
@MainActor func часть4494(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CFNetwork.CFNetServiceBrowserFlags.init(rawValue:CoreFoundation.CFOptionFlags)", { CFNetServiceBrowserFlags(rawValue: $0) } as @Sendable (CoreFoundation.CFOptionFlags) -> CFNetServiceBrowserFlags)
    } else {
        try обработать("CFNetwork.CFNetServiceBrowserFlags.init(rawValue:CoreFoundation.CFOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть4506(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CFNetwork.CFNetServiceRegisterFlags.init(rawValue:CoreFoundation.CFOptionFlags)", { CFNetServiceRegisterFlags(rawValue: $0) } as @Sendable (CoreFoundation.CFOptionFlags) -> CFNetServiceRegisterFlags)
    } else {
        try обработать("CFNetwork.CFNetServiceRegisterFlags.init(rawValue:CoreFoundation.CFOptionFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
