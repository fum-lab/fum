// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreFoundation
import Foundation
import GameController
@MainActor func часть8130(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "GameController.GCKeyCode.init(rawValue:CoreFoundation.CFIndex)", { GCKeyCode(rawValue: $0) } as @Sendable (CoreFoundation.CFIndex) -> GCKeyCode)
    } else {
        try обработать("GameController.GCKeyCode.init(rawValue:CoreFoundation.CFIndex)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
