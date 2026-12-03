// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation
import Vision

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б82c79d4c214f182ac31b2f59_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Vision.ImageHomographicAlignmentObservation.applyTransform(ImageHomographicAlignmentObservation,CoreImage.CIImage)", "CoreImage.CIImage", "{ $0.applyTransform(to: $1) } as @Sendable (ImageHomographicAlignmentObservation, CoreImage.CIImage) -> CoreImage.CIImage", { $0.applyTransform(to: $1) } as @Sendable (ImageHomographicAlignmentObservation, CoreImage.CIImage) -> CoreImage.CIImage, зависимости: ["CoreImage"])
        добавить("Vision.ImageTranslationAlignmentObservation.applyTransform(ImageTranslationAlignmentObservation,CoreImage.CIImage)", "CoreImage.CIImage", "{ $0.applyTransform(to: $1) } as @Sendable (ImageTranslationAlignmentObservation, CoreImage.CIImage) -> CoreImage.CIImage", { $0.applyTransform(to: $1) } as @Sendable (ImageTranslationAlignmentObservation, CoreImage.CIImage) -> CoreImage.CIImage, зависимости: ["CoreImage"])
        добавить("Vision.VNBarcodeObservation.barcodeDescriptor(VNBarcodeObservation)", "CoreImage.CIBarcodeDescriptor?", "{ $0.barcodeDescriptor } as @MainActor @Sendable (VNBarcodeObservation) -> CoreImage.CIBarcodeDescriptor?", { $0.barcodeDescriptor } as @MainActor @Sendable (VNBarcodeObservation) -> CoreImage.CIBarcodeDescriptor?, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("Vision.VNSequenceRequestHandler.perform(VNSequenceRequestHandler,[VNRequest],CoreImage.CIImage) throws", "Void", "{ try $0.perform($1, on: $2) } as @MainActor @Sendable (VNSequenceRequestHandler, [VNRequest], CoreImage.CIImage) throws -> Void", { try $0.perform($1, on: $2) } as @MainActor @Sendable (VNSequenceRequestHandler, [VNRequest], CoreImage.CIImage) throws -> Void, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
#endif
