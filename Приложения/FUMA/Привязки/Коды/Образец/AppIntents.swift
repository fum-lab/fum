// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import AppIntents
import Foundation
import HealthKit

@MainActor func примерAppIntents(_ значения: inout [String: String]) {
    значения["AppIntents.AudioContext.WorkoutIntensityLevel.init(rawValue:UInt)"] = String(AudioContext.WorkoutIntensityLevel.high.rawValue as UInt)
    значения["AppIntents.ConfirmationConditions.init(rawValue:Int)"] = String(ConfirmationConditions.lowConfidenceSource.rawValue as Int)
    значения["AppIntents.EntityOwnership.init(rawValue:Int)"] = String(EntityOwnership.public.rawValue as Int)
    значения["AppIntents.EntityPropertyModifiers.init(rawValue:Int)"] = String(EntityPropertyModifiers.readOnly.rawValue as Int)
    значения["AppIntents.IntentExecutionTargets.init(rawValue:Int)"] = String(IntentExecutionTargets.appIntentsExtension.rawValue as Int)
    значения["AppIntents.IntentModes.init(rawValue:Int)"] = String(IntentModes.background.rawValue as Int)
    значения["AppIntents.IntentPerson.ParameterMode.init(rawValue:String)"] = String(IntentPerson.ParameterMode.contact.rawValue as String)
    значения["AppIntents.LongRunningTaskOptions.init(rawValue:Int)"] = String(LongRunningTaskOptions.requiresGPU.rawValue as Int)
    значения["AppIntents.StringSearchScope.init(rawValue:String)"] = String(StringSearchScope.freeformVideo.rawValue as String)
    значения["AppIntents.VideoCategory.init(rawValue:String)"] = String(VideoCategory.freeform.rawValue as String)
}
