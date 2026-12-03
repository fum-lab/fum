// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreAudio
import Foundation

@MainActor func примерCoreAudio(_ значения: inout [String: String]) {
    значения["CoreAudio.AudioHardwareDirection.init(rawValue:UInt32)"] = String(AudioHardwareDirection.input.rawValue as UInt32)
    значения["CoreAudio.AudioHardwarePowerHint.init(rawValue:UInt32)"] = String(AudioHardwarePowerHint.favorSavingPower.rawValue as UInt32)
    значения["CoreAudio.AudioLevelControlTransferFunction.init(rawValue:UInt32)"] = String(AudioLevelControlTransferFunction.tranferFunction10Over1.rawValue as UInt32)
    значения["CoreAudio.CATapMuteBehavior.init(rawValue:Int)"] = String(CATapMuteBehavior.muted.rawValue as Int)
}
