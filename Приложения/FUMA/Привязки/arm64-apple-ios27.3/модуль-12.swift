// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import CoreImage
import Foundation

extension КаталогAPI {
    mutating func модуль12() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFoundation.AVCIImageFilteringParameters.sourceImage(AVCIImageFilteringParameters)", "CoreImage.CIImage", "{ $0.sourceImage } as @MainActor @Sendable (AVCIImageFilteringParameters) -> CoreImage.CIImage", { $0.sourceImage } as @MainActor @Sendable (AVCIImageFilteringParameters) -> CoreImage.CIImage, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AVFoundation.AVCIImageFilteringResult.ciContext(AVCIImageFilteringResult)", "CoreImage.CIContext?", "{ $0.ciContext } as @MainActor @Sendable (AVCIImageFilteringResult) -> CoreImage.CIContext?", { $0.ciContext } as @MainActor @Sendable (AVCIImageFilteringResult) -> CoreImage.CIContext?, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AVFoundation.AVCIImageFilteringResult.init(resultImage:CoreImage.CIImage,ciContext:CoreImage.CIContext?)", "AVCIImageFilteringResult", "{ AVCIImageFilteringResult(resultImage: $0, ciContext: $1) } as @MainActor @Sendable (CoreImage.CIImage, CoreImage.CIContext?) -> AVCIImageFilteringResult", { AVCIImageFilteringResult(resultImage: $0, ciContext: $1) } as @MainActor @Sendable (CoreImage.CIImage, CoreImage.CIContext?) -> AVCIImageFilteringResult, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AVFoundation.AVCIImageFilteringResult.resultImage(AVCIImageFilteringResult)", "CoreImage.CIImage", "{ $0.resultImage } as @MainActor @Sendable (AVCIImageFilteringResult) -> CoreImage.CIImage", { $0.resultImage } as @MainActor @Sendable (AVCIImageFilteringResult) -> CoreImage.CIImage, зависимости: ["CoreImage"], главныйАктор: true)
        добавить("AVFoundation.AVMetadataMachineReadableCodeObject.descriptor(AVMetadataMachineReadableCodeObject)", "CoreImage.CIBarcodeDescriptor?", "{ $0.descriptor } as @MainActor @Sendable (AVMetadataMachineReadableCodeObject) -> CoreImage.CIBarcodeDescriptor?", { $0.descriptor } as @MainActor @Sendable (AVMetadataMachineReadableCodeObject) -> CoreImage.CIBarcodeDescriptor?, зависимости: ["CoreImage"], главныйАктор: true)
    }
}
