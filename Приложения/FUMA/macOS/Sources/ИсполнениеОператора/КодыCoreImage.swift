// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыCoreImage() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("CoreImage.CIContextOption.rawValue(CIContextOption)", "String", "{ $0.rawValue } as @Sendable (CIContextOption) -> String", { $0.rawValue } as @Sendable (CIContextOption) -> String)
        добавить("CoreImage.CIDataMatrixCodeDescriptor.ECCVersion.rawValue(CIDataMatrixCodeDescriptor.ECCVersion)", "Int", "{ $0.rawValue } as @Sendable (CIDataMatrixCodeDescriptor.ECCVersion) -> Int", { $0.rawValue } as @Sendable (CIDataMatrixCodeDescriptor.ECCVersion) -> Int)
        добавить("CoreImage.CIDynamicRangeOption.rawValue(CIDynamicRangeOption)", "String", "{ $0.rawValue } as @Sendable (CIDynamicRangeOption) -> String", { $0.rawValue } as @Sendable (CIDynamicRangeOption) -> String)
        добавить("CoreImage.CIFormat.rawValue(CIFormat)", "Int32", "{ $0.rawValue } as @Sendable (CIFormat) -> Int32", { $0.rawValue } as @Sendable (CIFormat) -> Int32)
        добавить("CoreImage.CIImageAutoAdjustmentOption.rawValue(CIImageAutoAdjustmentOption)", "String", "{ $0.rawValue } as @Sendable (CIImageAutoAdjustmentOption) -> String", { $0.rawValue } as @Sendable (CIImageAutoAdjustmentOption) -> String)
        добавить("CoreImage.CIImageOption.rawValue(CIImageOption)", "String", "{ $0.rawValue } as @Sendable (CIImageOption) -> String", { $0.rawValue } as @Sendable (CIImageOption) -> String)
        добавить("CoreImage.CIImageRepresentationOption.rawValue(CIImageRepresentationOption)", "String", "{ $0.rawValue } as @Sendable (CIImageRepresentationOption) -> String", { $0.rawValue } as @Sendable (CIImageRepresentationOption) -> String)
        добавить("CoreImage.CIQRCodeDescriptor.ErrorCorrectionLevel.rawValue(CIQRCodeDescriptor.ErrorCorrectionLevel)", "Int", "{ $0.rawValue } as @Sendable (CIQRCodeDescriptor.ErrorCorrectionLevel) -> Int", { $0.rawValue } as @Sendable (CIQRCodeDescriptor.ErrorCorrectionLevel) -> Int)
        добавить("CoreImage.CIRAWDecoderVersion.rawValue(CIRAWDecoderVersion)", "String", "{ $0.rawValue } as @Sendable (CIRAWDecoderVersion) -> String", { $0.rawValue } as @Sendable (CIRAWDecoderVersion) -> String)
        добавить("CoreImage.CIRenderDestinationAlphaMode.rawValue(CIRenderDestinationAlphaMode)", "UInt", "{ $0.rawValue } as @Sendable (CIRenderDestinationAlphaMode) -> UInt", { $0.rawValue } as @Sendable (CIRenderDestinationAlphaMode) -> UInt)
    }
}
#endif
