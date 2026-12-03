// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreAudioKit
import Foundation
@MainActor func часть5142(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudioKit.AUGenericViewDisplayFlags.viewParametersDisplayFlag()", { AUGenericViewDisplayFlags.viewParametersDisplayFlag } as @Sendable () -> AUGenericViewDisplayFlags)
    } else {
        try обработать("CoreAudioKit.AUGenericViewDisplayFlags.viewParametersDisplayFlag()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudioKit.AUGenericViewDisplayFlags.rawValue(AUGenericViewDisplayFlags)", { $0.rawValue } as @Sendable (AUGenericViewDisplayFlags) -> UInt32)
    } else {
        try обработать("CoreAudioKit.AUGenericViewDisplayFlags.rawValue(AUGenericViewDisplayFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5145(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudioKit.AUGenericViewDisplayFlags.init(rawValue:UInt32)", { AUGenericViewDisplayFlags(rawValue: $0) } as @Sendable (UInt32) -> AUGenericViewDisplayFlags)
    } else {
        try обработать("CoreAudioKit.AUGenericViewDisplayFlags.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudioKit.AUGenericViewDisplayFlags.rawValue(AUGenericViewDisplayFlags)", { $0.rawValue } as @Sendable (AUGenericViewDisplayFlags) -> UInt32)
    } else {
        try обработать("CoreAudioKit.AUGenericViewDisplayFlags.rawValue(AUGenericViewDisplayFlags)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
