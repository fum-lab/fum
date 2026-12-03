// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AppIntents
import Foundation
import HealthKit

@MainActor func примерAppIntents(_ числа: inout [String: String]) {
    числа["AppIntents.AudioContext.WorkoutIntensityLevel.init(rawValue:UInt)"] = String(AudioContext.WorkoutIntensityLevel.high.rawValue as UInt)
    числа["AppIntents.ConfirmationConditions.init(rawValue:Int)"] = String(ConfirmationConditions.lowConfidenceSource.rawValue as Int)
    числа["AppIntents.EntityOwnership.init(rawValue:Int)"] = String(EntityOwnership.public.rawValue as Int)
    числа["AppIntents.EntityPropertyModifiers.init(rawValue:Int)"] = String(EntityPropertyModifiers.readOnly.rawValue as Int)
    числа["AppIntents.IntentExecutionTargets.init(rawValue:Int)"] = String(IntentExecutionTargets.appIntentsExtension.rawValue as Int)
    числа["AppIntents.IntentModes.init(rawValue:Int)"] = String(IntentModes.background.rawValue as Int)
    числа["AppIntents.LongRunningTaskOptions.init(rawValue:Int)"] = String(LongRunningTaskOptions.requiresGPU.rawValue as Int)
}
