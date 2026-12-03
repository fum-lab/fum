// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import PHASE

@MainActor func примерPHASE(_ числа: inout [String: String]) {
    числа["PHASE.PHASEAsset.AssetType.init(rawValue:Int)"] = String(PHASEAsset.AssetType.resident.rawValue as Int)
    числа["PHASE.PHASEAssetError.Code.init(rawValue:Int)"] = String(PHASEAssetError.Code.alreadyExists.rawValue as Int)
    числа["PHASE.PHASEAutomaticHeadTrackingFlags.init(rawValue:UInt)"] = String(PHASEAutomaticHeadTrackingFlags.orientation.rawValue as UInt)
    числа["PHASE.PHASECalibrationMode.init(rawValue:Int)"] = String(PHASECalibrationMode.absoluteSpl.rawValue as Int)
    числа["PHASE.PHASECullOption.init(rawValue:Int)"] = String(PHASECullOption.doNotCull.rawValue as Int)
    числа["PHASE.PHASECurveType.init(rawValue:Int)"] = String(PHASECurveType.cubed.rawValue as Int)
    числа["PHASE.PHASEEngine.UpdateMode.init(rawValue:Int)"] = String(PHASEEngine.UpdateMode.automatic.rawValue as Int)
    числа["PHASE.PHASEError.Code.init(rawValue:Int)"] = String(PHASEError.Code.initializeFailed.rawValue as Int)
    числа["PHASE.PHASEMaterialPreset.init(rawValue:Int)"] = String(PHASEMaterialPreset.brick.rawValue as Int)
    числа["PHASE.PHASEMedium.Preset.init(rawValue:Int)"] = String(PHASEMedium.Preset.air.rawValue as Int)
    числа["PHASE.PHASENormalizationMode.init(rawValue:Int)"] = String(PHASENormalizationMode.dynamic.rawValue as Int)
    числа["PHASE.PHASEPlaybackMode.init(rawValue:Int)"] = String(PHASEPlaybackMode.looping.rawValue as Int)
    числа["PHASE.PHASEPushStreamBufferOptions.init(rawValue:UInt)"] = String(PHASEPushStreamBufferOptions.default.rawValue as UInt)
    числа["PHASE.PHASEPushStreamCompletionCallbackCondition.init(rawValue:Int)"] = String(PHASEPushStreamCompletionCallbackCondition.dataRendered.rawValue as Int)
    числа["PHASE.PHASEReverbPreset.init(rawValue:Int)"] = String(PHASEReverbPreset.cathedral.rawValue as Int)
    числа["PHASE.PHASESoundEvent.PrepareHandlerReason.init(rawValue:Int)"] = String(PHASESoundEvent.PrepareHandlerReason.failure.rawValue as Int)
    числа["PHASE.PHASESoundEvent.PrepareState.init(rawValue:Int)"] = String(PHASESoundEvent.PrepareState.prepareInProgress.rawValue as Int)
    числа["PHASE.PHASESoundEvent.RenderingState.init(rawValue:Int)"] = String(PHASESoundEvent.RenderingState.paused.rawValue as Int)
    числа["PHASE.PHASESoundEvent.SeekHandlerReason.init(rawValue:Int)"] = String(PHASESoundEvent.SeekHandlerReason.failure.rawValue as Int)
    числа["PHASE.PHASESoundEvent.StartHandlerReason.init(rawValue:Int)"] = String(PHASESoundEvent.StartHandlerReason.failure.rawValue as Int)
    числа["PHASE.PHASESoundEventError.Code.init(rawValue:Int)"] = String(PHASESoundEventError.Code.apiMisuse.rawValue as Int)
    числа["PHASE.PHASESpatialPipeline.Flags.init(rawValue:UInt)"] = String(PHASESpatialPipeline.Flags.directPathTransmission.rawValue as UInt)
    числа["PHASE.PHASESpatializationMode.init(rawValue:Int)"] = String(PHASESpatializationMode.alwaysUseBinaural.rawValue as Int)
}
