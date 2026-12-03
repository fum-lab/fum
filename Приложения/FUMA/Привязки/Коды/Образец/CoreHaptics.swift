// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreHaptics
import Foundation

@MainActor func примерCoreHaptics(_ значения: inout [String: String]) {
    значения["CoreHaptics.CHHapticDynamicParameter.ID.init(rawValue:String)"] = String(CHHapticDynamicParameter.ID.audioAttackTimeControl.rawValue as String)
    значения["CoreHaptics.CHHapticEngine.FinishedAction.init(rawValue:Int)"] = String(CHHapticEngine.FinishedAction.leaveEngineRunning.rawValue as Int)
    значения["CoreHaptics.CHHapticEngine.StoppedReason.init(rawValue:Int)"] = String(CHHapticEngine.StoppedReason.applicationSuspended.rawValue as Int)
    значения["CoreHaptics.CHHapticError.Code.init(rawValue:Int)"] = String(CHHapticError.Code.badEventEntry.rawValue as Int)
    значения["CoreHaptics.CHHapticEvent.EventType.init(rawValue:String)"] = String(CHHapticEvent.EventType.audioContinuous.rawValue as String)
    значения["CoreHaptics.CHHapticEvent.ParameterID.init(rawValue:String)"] = String(CHHapticEvent.ParameterID.attackTime.rawValue as String)
    значения["CoreHaptics.CHHapticPattern.Key.init(rawValue:String)"] = String(CHHapticPattern.Key.event.rawValue as String)
}
