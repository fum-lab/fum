// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import DVDPlayback
import Darwin
import Foundation
@MainActor func часть7284(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "DVDPlayback.DVDState.init(rawValue:Darwin.OSStatus)", { DVDState(rawValue: $0) } as @Sendable (Darwin.OSStatus) -> DVDState?)
    } else {
        try обработать("DVDPlayback.DVDState.init(rawValue:Darwin.OSStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
