// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import ApplicationServices
import CoreFoundation
import Foundation
@MainActor func часть3714(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "ApplicationServices.AXPriority.init(rawValue:CoreFoundation.CFIndex)", { AXPriority(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> AXPriority?)
    } else {
        try обработать("ApplicationServices.AXPriority.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
