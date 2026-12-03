// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreML
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreML() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreML.MLComputeUnits.rawValue(MLComputeUnits)", "Int", "{ $0.rawValue } as @Sendable (MLComputeUnits) -> Int", { $0.rawValue } as @Sendable (MLComputeUnits) -> Int)
        добавить("CoreML.MLFeatureType.rawValue(MLFeatureType)", "Int", "{ $0.rawValue } as @Sendable (MLFeatureType) -> Int", { $0.rawValue } as @Sendable (MLFeatureType) -> Int)
        добавить("CoreML.MLFeatureValue.ImageOption.rawValue(MLFeatureValue.ImageOption)", "String", "{ $0.rawValue } as @Sendable (MLFeatureValue.ImageOption) -> String", { $0.rawValue } as @Sendable (MLFeatureValue.ImageOption) -> String)
        добавить("CoreML.MLImageSizeConstraintType.rawValue(MLImageSizeConstraintType)", "Int", "{ $0.rawValue } as @Sendable (MLImageSizeConstraintType) -> Int", { $0.rawValue } as @Sendable (MLImageSizeConstraintType) -> Int)
        добавить("CoreML.MLModelError.Code.rawValue(MLModelError.Code)", "Int", "{ $0.rawValue } as @Sendable (MLModelError.Code) -> Int", { $0.rawValue } as @Sendable (MLModelError.Code) -> Int)
        добавить("CoreML.MLModelMetadataKey.rawValue(MLModelMetadataKey)", "String", "{ $0.rawValue } as @Sendable (MLModelMetadataKey) -> String", { $0.rawValue } as @Sendable (MLModelMetadataKey) -> String)
        добавить("CoreML.MLMultiArrayDataType.rawValue(MLMultiArrayDataType)", "Int", "{ $0.rawValue } as @Sendable (MLMultiArrayDataType) -> Int", { $0.rawValue } as @Sendable (MLMultiArrayDataType) -> Int)
        добавить("CoreML.MLMultiArrayShapeConstraintType.rawValue(MLMultiArrayShapeConstraintType)", "Int", "{ $0.rawValue } as @Sendable (MLMultiArrayShapeConstraintType) -> Int", { $0.rawValue } as @Sendable (MLMultiArrayShapeConstraintType) -> Int)
        добавить("CoreML.MLTaskState.rawValue(MLTaskState)", "Int", "{ $0.rawValue } as @Sendable (MLTaskState) -> Int", { $0.rawValue } as @Sendable (MLTaskState) -> Int)
        добавить("CoreML.MLUpdateProgressEvent.rawValue(MLUpdateProgressEvent)", "Int", "{ $0.rawValue } as @Sendable (MLUpdateProgressEvent) -> Int", { $0.rawValue } as @Sendable (MLUpdateProgressEvent) -> Int)
    }
}
#endif
