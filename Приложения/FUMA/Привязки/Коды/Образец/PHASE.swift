// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PHASE

@MainActor func примерPHASE(_ значения: inout [String: String]) {
    значения["PHASE.PHASEAsset.AssetType.init(rawValue:Int)"] = String(PHASEAsset.AssetType.resident.rawValue as Int)
    значения["PHASE.PHASEAssetError.Code.init(rawValue:Int)"] = String(PHASEAssetError.Code.alreadyExists.rawValue as Int)
    значения["PHASE.PHASEAutomaticHeadTrackingFlags.init(rawValue:UInt)"] = String(PHASEAutomaticHeadTrackingFlags.orientation.rawValue as UInt)
    значения["PHASE.PHASECalibrationMode.init(rawValue:Int)"] = String(PHASECalibrationMode.absoluteSpl.rawValue as Int)
    значения["PHASE.PHASECullOption.init(rawValue:Int)"] = String(PHASECullOption.doNotCull.rawValue as Int)
    значения["PHASE.PHASECurveType.init(rawValue:Int)"] = String(PHASECurveType.cubed.rawValue as Int)
    значения["PHASE.PHASEEngine.UpdateMode.init(rawValue:Int)"] = String(PHASEEngine.UpdateMode.automatic.rawValue as Int)
    значения["PHASE.PHASEError.Code.init(rawValue:Int)"] = String(PHASEError.Code.initializeFailed.rawValue as Int)
    значения["PHASE.PHASEMaterialPreset.init(rawValue:Int)"] = String(PHASEMaterialPreset.brick.rawValue as Int)
    значения["PHASE.PHASEMedium.Preset.init(rawValue:Int)"] = String(PHASEMedium.Preset.air.rawValue as Int)
    значения["PHASE.PHASENormalizationMode.init(rawValue:Int)"] = String(PHASENormalizationMode.dynamic.rawValue as Int)
    значения["PHASE.PHASEPlaybackMode.init(rawValue:Int)"] = String(PHASEPlaybackMode.looping.rawValue as Int)
    значения["PHASE.PHASEPushStreamBufferOptions.init(rawValue:UInt)"] = String(PHASEPushStreamBufferOptions.default.rawValue as UInt)
    значения["PHASE.PHASEPushStreamCompletionCallbackCondition.init(rawValue:Int)"] = String(PHASEPushStreamCompletionCallbackCondition.dataRendered.rawValue as Int)
    значения["PHASE.PHASEReverbPreset.init(rawValue:Int)"] = String(PHASEReverbPreset.cathedral.rawValue as Int)
    значения["PHASE.PHASESoundEvent.PrepareHandlerReason.init(rawValue:Int)"] = String(PHASESoundEvent.PrepareHandlerReason.failure.rawValue as Int)
    значения["PHASE.PHASESoundEvent.PrepareState.init(rawValue:Int)"] = String(PHASESoundEvent.PrepareState.prepareInProgress.rawValue as Int)
    значения["PHASE.PHASESoundEvent.RenderingState.init(rawValue:Int)"] = String(PHASESoundEvent.RenderingState.paused.rawValue as Int)
    значения["PHASE.PHASESoundEvent.SeekHandlerReason.init(rawValue:Int)"] = String(PHASESoundEvent.SeekHandlerReason.failure.rawValue as Int)
    значения["PHASE.PHASESoundEvent.StartHandlerReason.init(rawValue:Int)"] = String(PHASESoundEvent.StartHandlerReason.failure.rawValue as Int)
    значения["PHASE.PHASESoundEventError.Code.init(rawValue:Int)"] = String(PHASESoundEventError.Code.apiMisuse.rawValue as Int)
    значения["PHASE.PHASESpatialCategory.init(rawValue:String)"] = String(PHASESpatialCategory.directPathTransmission.rawValue as String)
    значения["PHASE.PHASESpatialPipeline.Flags.init(rawValue:UInt)"] = String(PHASESpatialPipeline.Flags.directPathTransmission.rawValue as UInt)
    значения["PHASE.PHASESpatializationMode.init(rawValue:Int)"] = String(PHASESpatializationMode.alwaysUseBinaural.rawValue as Int)
}
