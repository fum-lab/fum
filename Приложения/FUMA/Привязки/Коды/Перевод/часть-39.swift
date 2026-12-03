// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import CoreAudio
import Foundation
@MainActor func часть5118(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioHardwareDirection.input()", { AudioHardwareDirection.input } as @Sendable () -> AudioHardwareDirection)
    } else {
        try обработать("CoreAudio.AudioHardwareDirection.input()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioHardwareDirection.rawValue(AudioHardwareDirection)", { $0.rawValue } as @Sendable (AudioHardwareDirection) -> UInt32)
    } else {
        try обработать("CoreAudio.AudioHardwareDirection.rawValue(AudioHardwareDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5121(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioHardwareDirection.init(rawValue:UInt32)", { AudioHardwareDirection(rawValue: $0) } as @Sendable (UInt32) -> AudioHardwareDirection?)
    } else {
        try обработать("CoreAudio.AudioHardwareDirection.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioHardwareDirection.rawValue(AudioHardwareDirection)", { $0.rawValue } as @Sendable (AudioHardwareDirection) -> UInt32)
    } else {
        try обработать("CoreAudio.AudioHardwareDirection.rawValue(AudioHardwareDirection)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5124(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioHardwarePowerHint.favorSavingPower()", { AudioHardwarePowerHint.favorSavingPower } as @Sendable () -> AudioHardwarePowerHint)
    } else {
        try обработать("CoreAudio.AudioHardwarePowerHint.favorSavingPower()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioHardwarePowerHint.rawValue(AudioHardwarePowerHint)", { $0.rawValue } as @Sendable (AudioHardwarePowerHint) -> UInt32)
    } else {
        try обработать("CoreAudio.AudioHardwarePowerHint.rawValue(AudioHardwarePowerHint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5127(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioHardwarePowerHint.init(rawValue:UInt32)", { AudioHardwarePowerHint(rawValue: $0) } as @Sendable (UInt32) -> AudioHardwarePowerHint?)
    } else {
        try обработать("CoreAudio.AudioHardwarePowerHint.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioHardwarePowerHint.rawValue(AudioHardwarePowerHint)", { $0.rawValue } as @Sendable (AudioHardwarePowerHint) -> UInt32)
    } else {
        try обработать("CoreAudio.AudioHardwarePowerHint.rawValue(AudioHardwarePowerHint)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5130(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioLevelControlTransferFunction.tranferFunction10Over1()", { AudioLevelControlTransferFunction.tranferFunction10Over1 } as @Sendable () -> AudioLevelControlTransferFunction)
    } else {
        try обработать("CoreAudio.AudioLevelControlTransferFunction.tranferFunction10Over1()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioLevelControlTransferFunction.rawValue(AudioLevelControlTransferFunction)", { $0.rawValue } as @Sendable (AudioLevelControlTransferFunction) -> UInt32)
    } else {
        try обработать("CoreAudio.AudioLevelControlTransferFunction.rawValue(AudioLevelControlTransferFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5133(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioLevelControlTransferFunction.init(rawValue:UInt32)", { AudioLevelControlTransferFunction(rawValue: $0) } as @Sendable (UInt32) -> AudioLevelControlTransferFunction?)
    } else {
        try обработать("CoreAudio.AudioLevelControlTransferFunction.init(rawValue:UInt32)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.AudioLevelControlTransferFunction.rawValue(AudioLevelControlTransferFunction)", { $0.rawValue } as @Sendable (AudioLevelControlTransferFunction) -> UInt32)
    } else {
        try обработать("CoreAudio.AudioLevelControlTransferFunction.rawValue(AudioLevelControlTransferFunction)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5136(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.CATapMuteBehavior.muted()", { CATapMuteBehavior.muted } as @Sendable () -> CATapMuteBehavior)
    } else {
        try обработать("CoreAudio.CATapMuteBehavior.muted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.CATapMuteBehavior.rawValue(CATapMuteBehavior)", { $0.rawValue } as @Sendable (CATapMuteBehavior) -> Int)
    } else {
        try обработать("CoreAudio.CATapMuteBehavior.rawValue(CATapMuteBehavior)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть5139(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.CATapMuteBehavior.init(rawValue:Int)", { CATapMuteBehavior(rawValue: $0) } as @Sendable (Int) -> CATapMuteBehavior?)
    } else {
        try обработать("CoreAudio.CATapMuteBehavior.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "CoreAudio.CATapMuteBehavior.rawValue(CATapMuteBehavior)", { $0.rawValue } as @Sendable (CATapMuteBehavior) -> Int)
    } else {
        try обработать("CoreAudio.CATapMuteBehavior.rawValue(CATapMuteBehavior)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
