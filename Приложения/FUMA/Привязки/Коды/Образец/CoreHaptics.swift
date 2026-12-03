// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreHaptics
import Foundation

@MainActor func примерCoreHaptics(_ числа: inout [String: String]) {
    числа["CoreHaptics.CHHapticEngine.FinishedAction.init(rawValue:Int)"] = String(CHHapticEngine.FinishedAction.leaveEngineRunning.rawValue as Int)
    числа["CoreHaptics.CHHapticEngine.StoppedReason.init(rawValue:Int)"] = String(CHHapticEngine.StoppedReason.applicationSuspended.rawValue as Int)
    числа["CoreHaptics.CHHapticError.Code.init(rawValue:Int)"] = String(CHHapticError.Code.badEventEntry.rawValue as Int)
}
