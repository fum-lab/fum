// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import PHASE

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыPHASE() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("PHASE.PHASEAsset.AssetType.rawValue(PHASEAsset.AssetType)", "Int", "{ $0.rawValue } as @Sendable (PHASEAsset.AssetType) -> Int", { $0.rawValue } as @Sendable (PHASEAsset.AssetType) -> Int)
        добавить("PHASE.PHASEAssetError.Code.rawValue(PHASEAssetError.Code)", "Int", "{ $0.rawValue } as @Sendable (PHASEAssetError.Code) -> Int", { $0.rawValue } as @Sendable (PHASEAssetError.Code) -> Int)
        добавить("PHASE.PHASEAutomaticHeadTrackingFlags.rawValue(PHASEAutomaticHeadTrackingFlags)", "UInt", "{ $0.rawValue } as @Sendable (PHASEAutomaticHeadTrackingFlags) -> UInt", { $0.rawValue } as @Sendable (PHASEAutomaticHeadTrackingFlags) -> UInt)
        добавить("PHASE.PHASECalibrationMode.rawValue(PHASECalibrationMode)", "Int", "{ $0.rawValue } as @Sendable (PHASECalibrationMode) -> Int", { $0.rawValue } as @Sendable (PHASECalibrationMode) -> Int)
        добавить("PHASE.PHASECullOption.rawValue(PHASECullOption)", "Int", "{ $0.rawValue } as @Sendable (PHASECullOption) -> Int", { $0.rawValue } as @Sendable (PHASECullOption) -> Int)
        добавить("PHASE.PHASECurveType.rawValue(PHASECurveType)", "Int", "{ $0.rawValue } as @Sendable (PHASECurveType) -> Int", { $0.rawValue } as @Sendable (PHASECurveType) -> Int)
        добавить("PHASE.PHASEEngine.UpdateMode.rawValue(PHASEEngine.UpdateMode)", "Int", "{ $0.rawValue } as @Sendable (PHASEEngine.UpdateMode) -> Int", { $0.rawValue } as @Sendable (PHASEEngine.UpdateMode) -> Int)
        добавить("PHASE.PHASEError.Code.rawValue(PHASEError.Code)", "Int", "{ $0.rawValue } as @Sendable (PHASEError.Code) -> Int", { $0.rawValue } as @Sendable (PHASEError.Code) -> Int)
        добавить("PHASE.PHASEMaterialPreset.rawValue(PHASEMaterialPreset)", "Int", "{ $0.rawValue } as @Sendable (PHASEMaterialPreset) -> Int", { $0.rawValue } as @Sendable (PHASEMaterialPreset) -> Int)
        добавить("PHASE.PHASEMedium.Preset.rawValue(PHASEMedium.Preset)", "Int", "{ $0.rawValue } as @Sendable (PHASEMedium.Preset) -> Int", { $0.rawValue } as @Sendable (PHASEMedium.Preset) -> Int)
        добавить("PHASE.PHASENormalizationMode.rawValue(PHASENormalizationMode)", "Int", "{ $0.rawValue } as @Sendable (PHASENormalizationMode) -> Int", { $0.rawValue } as @Sendable (PHASENormalizationMode) -> Int)
        добавить("PHASE.PHASEPlaybackMode.rawValue(PHASEPlaybackMode)", "Int", "{ $0.rawValue } as @Sendable (PHASEPlaybackMode) -> Int", { $0.rawValue } as @Sendable (PHASEPlaybackMode) -> Int)
        добавить("PHASE.PHASEPushStreamBufferOptions.rawValue(PHASEPushStreamBufferOptions)", "UInt", "{ $0.rawValue } as @Sendable (PHASEPushStreamBufferOptions) -> UInt", { $0.rawValue } as @Sendable (PHASEPushStreamBufferOptions) -> UInt)
        добавить("PHASE.PHASEPushStreamCompletionCallbackCondition.rawValue(PHASEPushStreamCompletionCallbackCondition)", "Int", "{ $0.rawValue } as @Sendable (PHASEPushStreamCompletionCallbackCondition) -> Int", { $0.rawValue } as @Sendable (PHASEPushStreamCompletionCallbackCondition) -> Int)
        добавить("PHASE.PHASEReverbPreset.rawValue(PHASEReverbPreset)", "Int", "{ $0.rawValue } as @Sendable (PHASEReverbPreset) -> Int", { $0.rawValue } as @Sendable (PHASEReverbPreset) -> Int)
        добавить("PHASE.PHASESoundEvent.PrepareHandlerReason.rawValue(PHASESoundEvent.PrepareHandlerReason)", "Int", "{ $0.rawValue } as @Sendable (PHASESoundEvent.PrepareHandlerReason) -> Int", { $0.rawValue } as @Sendable (PHASESoundEvent.PrepareHandlerReason) -> Int)
        добавить("PHASE.PHASESoundEvent.PrepareState.rawValue(PHASESoundEvent.PrepareState)", "Int", "{ $0.rawValue } as @Sendable (PHASESoundEvent.PrepareState) -> Int", { $0.rawValue } as @Sendable (PHASESoundEvent.PrepareState) -> Int)
        добавить("PHASE.PHASESoundEvent.RenderingState.rawValue(PHASESoundEvent.RenderingState)", "Int", "{ $0.rawValue } as @Sendable (PHASESoundEvent.RenderingState) -> Int", { $0.rawValue } as @Sendable (PHASESoundEvent.RenderingState) -> Int)
        добавить("PHASE.PHASESoundEvent.SeekHandlerReason.rawValue(PHASESoundEvent.SeekHandlerReason)", "Int", "{ $0.rawValue } as @Sendable (PHASESoundEvent.SeekHandlerReason) -> Int", { $0.rawValue } as @Sendable (PHASESoundEvent.SeekHandlerReason) -> Int)
        добавить("PHASE.PHASESoundEvent.StartHandlerReason.rawValue(PHASESoundEvent.StartHandlerReason)", "Int", "{ $0.rawValue } as @Sendable (PHASESoundEvent.StartHandlerReason) -> Int", { $0.rawValue } as @Sendable (PHASESoundEvent.StartHandlerReason) -> Int)
        добавить("PHASE.PHASESoundEventError.Code.rawValue(PHASESoundEventError.Code)", "Int", "{ $0.rawValue } as @Sendable (PHASESoundEventError.Code) -> Int", { $0.rawValue } as @Sendable (PHASESoundEventError.Code) -> Int)
        добавить("PHASE.PHASESpatialCategory.rawValue(PHASESpatialCategory)", "String", "{ $0.rawValue } as @Sendable (PHASESpatialCategory) -> String", { $0.rawValue } as @Sendable (PHASESpatialCategory) -> String)
        добавить("PHASE.PHASESpatialPipeline.Flags.rawValue(PHASESpatialPipeline.Flags)", "UInt", "{ $0.rawValue } as @Sendable (PHASESpatialPipeline.Flags) -> UInt", { $0.rawValue } as @Sendable (PHASESpatialPipeline.Flags) -> UInt)
        добавить("PHASE.PHASESpatializationMode.rawValue(PHASESpatializationMode)", "Int", "{ $0.rawValue } as @Sendable (PHASESpatializationMode) -> Int", { $0.rawValue } as @Sendable (PHASESpatializationMode) -> Int)
    }
}
#endif
